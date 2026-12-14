# 08 — BFF and client app

**Answer first.** The console, `rdbms-console`, lives in this repository under `console/` (monorepo, decision 2026-12-12; layout in [09](09-structure-fsd-ddd.md)). A .NET 10 `hexasync.bff` (YARP) serves a **Vue 3.5** SPA from one image (Vue 3.5.47 is the latest release on npm, checked 2026-12-12; Vue 4 does not exist). The UI stack follows control-center and dashboard-v2 (decision 2026-12-12): **shadcn-vue components from `@beehexa/shadcn-vue`** on reka-ui, Tailwind CSS v4, TanStack Vue Query 5, TanStack Vue Table 8, zod, vue-router, vue-i18n, Monaco. Ant Design Vue is **removed**. Foundations, tokens and rules follow beehexa.design strictly. It proxies `/proxy/rdbms/**` to the gateway's `/api/**` (control and data routes on the one gateway port), plus `/proxy/rdbms-graphql/**` and `/proxy/rdbms-odata/**` through aliases, exactly like dashboard-v2 and control-center (decision 2026-12-12). SSO is off; there is no IAM. Release 1 has seven pages: setup wizard (store setup and key ring), connections (with the health monitor), connection detail (conditions, Checks, analyze runs), schema explorer, playground, background jobs and settings; each arrives in one of the UI-visible slices U1–U9 of the [spine](../arch-data-gateway.md#delivery-slices) (Decision Z4). The Audit page is removed (Audit deferred, decision 2026-12-12). The MCP install page, the header switch for the global **system mode** (decision 2026-12-11) and the connection environment controls are roadmap with MCP (Decision Z2); their design stays below, marked roadmap. Business behavior is unchanged. Basis: D8, D10, D13 in [ideas.md](../../brainstorm-data-gateway/ideas.md); [codebase-r1-1.md](../../research-data-gateway/digests/codebase-r1-1.md); AD-12 and AD-18 in the [spine](../arch-data-gateway.md) (AD-20 is roadmap).

## Stack sources (read 2026-12-12)

| Concern | Choice | Evidence |
|---|---|---|
| Framework | Vue 3.5 (latest 3.5.47) + Vite + TypeScript | npm registry `vue@latest` = 3.5.47; control-center `ClientApp/package.json` `vue 3.5.47`; dashboard-v2 `package.json` `vue ^3.5.33` |
| Components | `@beehexa/shadcn-vue` (all shadcn-vue components styled with beehexa tokens, reka-ui primitives) | `/config/workspaces/beehexa.design/packages/shadcn-vue/README.md`; control-center `ClientApp/components.json` (`style: reka-nova`, Tailwind v4, lucide) |
| Styling | Tailwind CSS v4 setup from the `@beehexa/shadcn-vue` README; `@beehexa/design-tokens/css` first | control-center `ClientApp/src/main.ts` lines 7-10 |
| Server state | TanStack Vue Query 5 (`useInfiniteQuery` for cursor lists) | dashboard-v2 `src/entities/job/api/useJobsListQuery.ts`, `src/entities/job/lib/jobsPagination.ts` |
| Tables | TanStack Vue Table 8 inside shadcn `Table` | control-center `@tanstack/vue-table 8.21.3` |
| Forms and validation | `vee-validate` + zod (shadcn Form) | `@beehexa/shadcn-vue` dependency list; dashboard-v2 `zod ^4` |
| Advanced filter UI | Port of dashboard-v2 filter tree (`FilterGroup`, `FilterSummary`) rebuilt on shadcn | [11](11-system-entity-list-contract.md#advanced-filter-learned-from-dashboard-v2) |
| Architecture | FSD enforced by steiger | dashboard-v2 `src/` layers; [09](09-structure-fsd-ddd.md#frontend-fsd) |
| Editor | Monaco (dashboard-v2 `monaco-editor ^0.55`) | dashboard-v2 `src/shared/ui/monaco` |

## Repo layout

See [09 — structure](09-structure-fsd-ddd.md#monorepo-layout-decision-2026-12-12) for the full tree. The console slices are:

```
console/
  server/                      # .NET 10 BFF (hexasync.bff), Dockerfile.bff builds the SPA
  src/
    app/        router, providers (QueryClient, i18n, theme), styles
    pages/      setup, connections, connection-detail, schema, playground, background-jobs, settings, mcp
    widgets/    app-frame, system-mode-bar, entity-list (search + filter + cursor), connection-monitor,
                connect-stepper, results-table, sql-preview, schema-tree
    features/   test-connection, save-connection, retest-connection, set-environment, set-policy,
                switch-system-mode, run-analyze, edit-annotation, revert-annotation, run-query,
                issue-mcp-key, switch-store, filter-entities, edit-setting, job-edit, job-run-now,
                check-override
                (roadmap with MCP, Decision Z2: pages/mcp, widgets/system-mode-bar, features set-environment,
                switch-system-mode, issue-mcp-key, entities mcp-key and system mode)
    entities/   connection, schema, annotation, analyze-run, query, mcp-key, system (health, store, mode),
                setting, job, job-run
    shared/     api/fetchClient.ts, api/listContract.ts, ui/filters, ui/dialect-form, lib/zod
```

Tooling: pnpm or Yarn 4 (follow dashboard-v2: Yarn 4), Vite, Vitest, Playwright, steiger, knip. Services are hand-written with zod schemas and no codegen, like dashboard-v2 `src/entities/mcp4retail/api/mcp4RetailService.ts`.

## BFF configuration

Decision 2026-12-12: reuse the `hexasync.bff` NuGet package **1.10.44** and follow its convention exactly, as the two existing apps do:

| Evidence | Path |
|---|---|
| Package reference 1.10.44 | `/config/workspaces/dashboard-v2/server/hexasync.dashboard-v2.bff.csproj` line 18; `/config/workspaces/control-center/src/hexasync.controlcenter.bff/hexasync.controlcenter.bff.csproj` line 11 |
| Wiring: `AddHexaSyncBff(...)` then `MapHexaSyncBff()` | `/config/workspaces/dashboard-v2/server/Program.cs` lines 55, 69; `/config/workspaces/control-center/src/hexasync.controlcenter.bff/Program.cs` lines 43, 62 |
| Env convention | `/config/workspaces/dashboard-v2/general.env` lines 83–116 |
| Prefix rule `<X>` → lower case, `_` → `-` | `/config/workspaces/hexasync.libraries/src/hexasync.bff/Proxy/DynamicProxyConfigLoader.cs` line 91 |

| Variable | Route |
|---|---|
| `<X>_SERVICE_URL` | `/proxy/<x>/**` → `{url}/api/{**catch-all}` |
| Value of `<X>_SERVICE_URL` | A URL, **or the name of another `*_SERVICE_URL` variable** (alias), so one upstream backs several routes |
| `<X>_PATH_PATTERN` | Overrides the upstream path for that prefix |
| `<X>_EXTERNAL_URL` | Passthrough `/proxy/<x>/**` → `{url}/{**catch-all}`, no auth (not used here) |

```env
# One gateway service, one port (like other HexaSync backends)
# /proxy/rdbms/v1/connections -> {url}/api/v1/connections ; /proxy/rdbms/v1/connect -> {url}/api/v1/connect
RDBMS_SERVICE_URL=http://rdbms-gateway:5000
# Alias (valid by design): same upstream, root paths outside /api
# /proxy/rdbms-graphql/ -> {url}/graphql
RDBMS_GRAPHQL_SERVICE_URL=RDBMS_SERVICE_URL
RDBMS_GRAPHQL_PATH_PATTERN=/graphql
# /proxy/rdbms-odata/orders -> {url}/odata/orders
RDBMS_ODATA_SERVICE_URL=RDBMS_SERVICE_URL
RDBMS_ODATA_PATH_PATTERN=/odata/{**catch-all}
# SSO_* left unset: no IAM in this phase
```

| Rule | Reason |
|---|---|
| The BFF has no business logic | D8 ("BFF stays thin") |
| No separate admin port, no `127.0.0.1` binding, no `RDBMS_ADMIN_SERVICE_URL`, no `RequireHost` filtering | Decision 2026-12-12; control and data planes are route groups and DDD modules in code only |
| Ingress exposes no gateway path in release 1 (only `/mcp` by path when MCP returns from the roadmap, Decision Z2); the BFF reaches the gateway on the cluster network | Keeps control routes off the public edge without IAM |
| No Bearer is injected while SSO is off | No IAM; this is a recorded constraint |
| `X-Connection-Id`, `X-Cursor-Columns`, `X-Page-Size`, `X-Dry-Run` pass through | Gateway contract |

`STATISTICS_SERVICE_URL=PROFILES_SERVICE_URL` with `STATISTICS_PATH_PATTERN=/statistics-proxy/api/{**catch-all}` in `general.env` is the precedent for an alias with a path outside `/api`.

## Pages

Delivery (Decision Z4, 2026-12-14; refines Decision N): slices are vertical and UI-first — **each slice ships its UI and backend together and ends with something a person can see, click and test in the console**. The Slice column names the U-slice that makes each page usable ([spine delivery slices](../arch-data-gateway.md#delivery-slices)); the former R-slice is in parentheses, because the epic files still use it.

| Slice | Page | Route | Main components | Gateway calls |
|---|---|---|---|---|
| U1 (R1) | App frame and home | `/` | `widgets/app-frame` (header, side navigation, page header), gateway health card | `/system/health` |
| U2 (R2) | Setup wizard (store setup) | `/setup` | shadcn `Stepper`, dialect form, `Alert`, key ring card | `GET/POST/PUT /system/store*`, `/system/restart`, `/system/health` |
| U2 (R2) | Settings | `/settings` | `entity-list` of catalog settings, edit drawer with the key's validator ([00](00-system-store-and-bootstrap.md#settings-key-catalog)) | `/system/settings*` |
| U3 (R3; U4 adds the analyze step, U8 the monitor actions; U9 adds Firebird) | Connections (health monitor) | `/connections` | `entity-list` widget (search box, advanced filter, cursor "Load more"), `connection-monitor` columns (health `Badge`, problem, condition badges, action), `Sheet` form with dialect picker and `connect-stepper` | `/connections`, `/connect`, `/{id}/test`, `/analyze` (from U4) |
| U3 (R3; U4 adds the Analyze runs tab, U8 the Checks tab) | Connection detail | `/connections/:id` | Conditions panel, read-only policy values (the policy form is deferred; the policy is changed through `PATCH /api/v1/connections/{id}/policy`, Decision Y8), **Checks** tab ([12](12-background-jobs.md#console)), **Analyze runs** tab (`entity-list`) | `/connections/{id}`, `/{id}/checks*`, `/{id}/analyze-runs`, `/system/jobs/{jobKey}/run` |
| U4 (R4; U5 adds the SDL and CSDL tabs) | Schema explorer | `/schema` (connection chooser, the Schema navigation entry), `/connections/:id/schema` | connection chooser (name and dialect, the Playground's connection picker), table tree, columns table, inline annotation editor, SDL/CSDL tabs (Shiki code block) | `/analyze`, `/schema`, `/schema/annotations` |
| U8 (R4) | Background jobs | `/jobs` | `entity-list` of jobs, edit drawer, Run now, runs history ([12](12-background-jobs.md#console)) | `/system/jobs*`, `/system/job-runs` |
| U5 dry run, U6 real reads, U7 writes (R5, R6) | Playground | `/playground` | connection picker (name and dialect), Monaco, headers panel, "Dry run" toggle (default off), results table, SQL preview | `/graphql`, `/odata` (with or without `X-Dry-Run: true`) |
| Roadmap (R7; Decision Z2) | MCP install | `/mcp` | key list (`entity-list`), recipe `Tabs`, current system mode | `/system/mcp-keys`, `/system/mcp-info`, `/system/mode` |

Release 1 removes from the pages above (roadmap with MCP, Decision Z2): the system-mode bar placeholder (former R1) and the system mode switch (former R2), the environment radio, environment tag and MCP-executable badge on Connections, the `/{id}/environment` call, and the environment and system-mode badges in the playground.

### App frame, navigation and home (R1)

Screens and states of the R1 shell, moved from the R1 stories on 2026-12-14.

| Element | Behavior |
|---|---|
| Navigation | Side navigation entries System (home `/`), Setup, Connections, Schema, Playground, Background jobs and Settings; each entry opens its page. The MCP install entry is roadmap (Decision Z2) |
| Page not shipped yet | The page shows an empty state that names the slice that brings it, for example "Arrives in U3 — Connections" |
| Schema entry (architect r16, 2026-12-14) | Opens `/schema`, which needs no selected connection. Before U4 ships it shows the empty state "Arrives in U4 — Schema". From U4 it lists the saved connections by name and dialect; picking one opens `/connections/:id/schema`. With no saved connection it shows the empty state "No connection yet" with a link to **Connections**. |
| Gateway health card (home) | Reads `GET /proxy/rdbms/v1/system/health` through TanStack Query and refetches every 30 s. Shows ✅ `Gateway reachable` with version and uptime, or ❌ `Gateway unreachable` with the HTTP status or network error and a **Retry** button |
| Error display | A ProblemDetails from the BFF shows its `title` and `code`, never a raw stack trace |

### Setup wizard

| Step | Behavior |
|---|---|
| Banner | On first run, `health.store.source == "default"` shows "Running on built-in SQLite. Switch the system store?" |
| Store status | Provider, source, latest migration and ✅ `Ready` / ❌ `Unavailable` (icon and text) from `/system/health` (moved from R2 story 1, 2026-12-14) |
| 1 Choose | Radio cards for SQLite, PostgreSQL, SQL Server, plus Firebird marked "experimental" (disabled unless health reports the flag; its verification runs in slice U9, [00 flagged providers](00-system-store-and-bootstrap.md#flagged-store-providers-r7)). The MySQL and MariaDB cards are roadmap with their dialect packs (Decision Z3); no Oracle card while Oracle is set aside (Decision O1) |
| 2 Fields | `shared/ui/dialect-form` renders the fields for the chosen dialect: SQLite path; host, port, database, user, password and SSL; Oracle service name; Firebird file path and charset. The target-connection drawer reuses the same component, but saves through a different API. |
| 3 Test | `POST /system/store/test` shows the version, or the error and a hint |
| 4 Save | `PUT /system/store` migrates the candidate store, keeps `system.env.prev` and writes `system.env`; `store-migration-failed` returns to step 2. If `overriddenByProcessEnv`, a warning explains that an environment variable wins. |
| 5 Restart | "Restart now" (service mode) or "Restart later" (restart-only, decision L); then poll `/system/health` until the provider changes. If the new store stays unreachable, the page shows the manual rollback (restore `system.env.prev`, restart) |
| Extra | Key ring status card (protector, canary, count of connections with `CredentialsReadable=false` and a link to the list filtered by `health:failing`) ([00](00-system-store-and-bootstrap.md#startup-sequence)). It also shows the key ring location and the canary as ✅ `OK` / ⚠️ `Mismatch`; on a mismatch it shows the ops guidance "back up the store and `{dataDir}/keys` together" (moved from R2 story 2, 2026-12-14) |

### Connections

Each table row shows the dialect icon, the name, the redacted host and database, the version, an advisory health badge, the condition badges and "Last connected <time>" (the environment tag and the MCP-executable badge are roadmap, Decision Z2), with the recommended action button plus Retest, Edit and Delete (see [Connection monitor](#connection-monitor-health)). Status badges and table use follow the beehexa.design usage notes (codebase digest: "badge for row status", selected-row rule D24). The drawer's **Connect** button runs the [Connect flow](#connect-flow-client-side-orchestration). Its dialect picker lists the release-1 dialects in plan order (Decision Z3): PostgreSQL, the reference dialect, from U3, and Firebird from U9; each dialect pack's Connect story enables its dialect (connect, test and save only; reads arrive with the pack's Read SQL story; Decision P1). The roadmap dialects (SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+ and 2008 / 2008 R2) arrive with their packs; Oracle is not listed while it is set aside. A row with `CredentialsReadable=false` shows 🔑 `Credentials unreadable` and its action **Re-enter credentials** opens the drawer on the connection string. Roadmap, not in this plan (Decision Z2): the drawer's environment radio (`Sandbox` / `Production`, default `Production`), saved at once with no confirmation step (Decision Y1), with the row's environment tag and MCP-executable badge showing the effect under the current system mode.

### Connection monitor (health)

Health is advisory: the console never disables an action because of it; each action runs and shows its own real error. Source of truth: [01 health conditions](01-connections.md#connection-health-conditions-decision-2026-12-12). Background jobs keep the stored values current ([12](12-background-jobs.md), decision J); a refresh button and the list query's normal refetch show them, and `lastCheckedAt` age tells the operator how fresh each badge is. Age over 2× the job interval shows ⚪ `Stale` with **Run check now**.

| Column | Content |
|---|---|
| Health | 🟢 `Healthy`, 🟡 `Degraded`, 🔴 `Failing`, ⚪ `Unknown` (filter chips by health) |
| Problem | First non-`true` condition: icon + condition label + reason text, e.g. 🔌 `Unreachable — authentication failed` |
| Conditions | Five compact badges (🔑 Credentials, 🔌 Reachable, 🧪 Analyzed, 🧬 Schema, 📝 Annotations); tooltip = message, "since `lastTransitionAt`", "checked `lastCheckedAt` ago" |
| Last connected | Relative time of `lastConnectedAt` |
| Action | Recommended action button for the first non-`true` condition |

| Reason | Badge | Action button |
|---|---|---|
| `credentials-unreadable` | 🔑 Credentials unreadable | **Re-enter credentials** (drawer, connection string field) |
| `connect-auth-failed`, `connect-tls-failed`, `connect-database-not-found` | 🔌 Cannot connect — <reason> | **Edit connection**, then **Retest** |
| `connect-network-unreachable`, `connect-timeout`, `connect-driver-error`, `server-version-unsupported` | 🔌 Cannot connect — <reason> | **Retest** |
| `never-tested` | ⚪ Not tested | **Retest** |
| `never-analyzed` | ⚪ Not analyzed | **Run analyze** |
| `analyze-running` | ⏳ Analyzing | **View run** |
| `interrupted-by-restart`, `too-many-tables`, `statement-timeout`, `introspection-permission-denied` | 🧪 Analyze failed — <reason> | **View run**, **Re-analyze** |
| `schema-drift` | 🧬 Schema changed | **Refresh schema** (re-analyze; the run shows the diff) |
| `annotations-orphaned` | 📝 N annotations point to missing columns | **Review annotations** |
| `schema-fingerprint-mismatch` | 🧬 Schema changed (background check) | **Refresh schema** |
| `analyze-run-stalled` | 🧪 Analyze stalled | **Re-analyze** |
| `check-stale` | ⚪ Stale — last checked N min ago | **Run check now** |

### Background jobs

Page (`pages/background-jobs`), edit drawer, Run now, runs history and the connection **Checks** tab (on `pages/connection-detail`) are specified in [12 Console](12-background-jobs.md#console).

### Connect flow (client-side orchestration)

Decision 2026-12-12: the gateway never chains calls; the console's **Connect** button runs independent calls in order and shows them as a stepper with a progress bar. Delivery (Decision Z4, 2026-12-14): U3 ships steps 1–2 (test, save); U4 adds step 3 (analyze) and **Retry analyze**.

| Step | Call | Done when | On failure |
|---|---|---|---|
| 1 Test | `POST /proxy/rdbms/v1/connect` | 200; the step summary shows the server version and the returned capabilities (for example `limitStyle` `fetch-first`, `seekStyle` `or-expanded`, `returningRows` `multiple`) | Stop; show the category code and safe message (e.g. ❌ "Login failed for the given user"); actions **Retry test** and **Edit** |
| 2 Save | `POST /proxy/rdbms/v1/connections` (or `PUT` when editing) | 201/200 | Stop; show the code (e.g. `connection-name-taken`); **Retry save** without re-testing |
| 3 Analyze (R4) | `POST /proxy/rdbms/v1/analyze`, then poll `GET …/analyze/runs/{runId}` every 1 s; a 409 `analyze-already-running` follows the `runId` from the problem body | run `succeeded` | Stop; connection stays saved; show `error.code`; **Retry analyze** re-runs only step 3 (no re-save) |

| UI rule | Detail |
|---|---|
| Step states | Each step shows icon + text: ⏳ `Pending`, 🔄 `Running`, ✅ `Done`, ❌ `Failed` (never color alone) |
| Elapsed time | Each running or finished step shows its elapsed time (e.g. "Analyze — Running 4.2 s") |
| Smooth progress | One progress bar across the steps; the current step animates; completed steps collapse to a one-line summary |
| Resume | Retry starts from the failed step with the results of the earlier steps (saved connection id kept in the feature's state) |
| Close | Closing the drawer during step 3 keeps the run going server-side; the row shows the run status until it ends |

### System mode switch

**Roadmap, not in this plan (Decision Z2, user, 2026-12-14).** The system mode exists only to gate MCP execution, so release 1 has no mode bar, switch or MCP-executable badge; this design is kept for the [MCP agent access](../../../docs/ProductRoadmap.md#mcp-agent-access) roadmap item.

| Element | Behavior |
|---|---|
| Header badge (every page) | 🟢 `SANDBOX MODE — agents execute on sandbox connections only` or 🔴 `PRODUCTION MODE — agents can execute on production connections`. The text label always comes with the color, so the state does not depend on color alone. |
| Switch | shadcn `Switch` next to the badge, calling `PUT /proxy/rdbms/v1/system/mode` with `If-Match` |
| Switching | No confirmation in either direction (Decision Y1): the switch sends the `PUT` at once and the new mode applies to the next MCP call. An optional reason field may be filled; it is never required |
| Stale ETag | A 412 from the `PUT` shows a reload prompt (moved from R2 story 4, 2026-12-14) |
| MCP-executable badge per connection | ✅ `Executable by MCP` / ⛔ `Learn and validate only`, computed from environment × mode ([07](07-mcp.md#execution-rule-system-mode--connection-environment)) |
| Change record | The bar shows the last change time and caller from `GET /system/mode`; a full history is part of Audit, deferred |

### Schema explorer

The left panel holds a searchable table list with read-only, no-PK and orphan markers. The right panel holds a columns table (name, type, nullable, key, note, enum, hidden) with inline edit; saves go through a bulk PATCH and show the agent author with a history popover. Tabs show the generated SDL and CSDL. A "Refresh (analyze)" action starts a run, shows its status, and shows the diff summary in a modal when the run succeeds. Analyze always stores the new snapshot, so the modal only informs. Each annotation version in the history popover has a Revert action (`POST …/annotations/{id}/revert`). Saves send `If-Match`; a 412 reloads the annotations and asks the user to re-apply.

### Playground

```mermaid
flowchart LR
  P[Connection picker: name and dialect] --> M[Monaco: GraphQL / OData toggle]
  H[Headers: X-Cursor-Columns, X-Page-Size, variables] --> M
  D{Dry run toggle} -->|on| V[Send X-Dry-Run: true → compiled SQL + parameter types]
  D -->|off, default| R[Run without header → results table + pageInfo + Next page]
  V --> E[Errors panel: code, message, line]
  R --> E
```

| Feature | Detail |
|---|---|
| Monaco | GraphQL language with the SDL loaded for completion (Assumption: `monaco-graphql`); OData as a plain URL line with a `$filter` snippet list |
| Dry run toggle (UI only, R5) | Off by default on every page load and connection change; the console never turns it on by itself, not after a write either (Decision Y1). While on, Run sends `X-Dry-Run: true` and shows the SQL preview; the gateway makes no target database call. There is no "Validate" button |
| Connection label (UI only) | The run bar always shows the selected connection's name and dialect, so the developer sees which database a run hits. Display only: it never blocks or delays a run, and no warning or dialog appears. The API has no default, warning or confirmation for dry run. The environment badge (🟢 `Sandbox` / 🔴 `Production`) is roadmap with the environment (Decision Z2) |
| Run | Calls `/proxy/rdbms-graphql/` or `/proxy/rdbms-odata/<path>` with the headers |
| Next page | Uses `endCursor` / `@odata.nextLink` (real runs only) |
| SQL preview | From the dry-run response; parameter names and types only, no values |
| Writes (R6) | Create, update, delete and upsert (`upsertX(item)`, OData `PUT` by key). With Dry run off, Run sends the write at once on any connection: no confirmation dialog, typed name, dry-run preflight or cancel step (Decision Y1; [Playground writes](#playground-writes-r6)). Humans may write where policy allows; the system-mode rule (roadmap with MCP, Decision Z2) applies to MCP only |

#### Playground OData tab (R5)

Moved unchanged from [R5 story 6](../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-preview-an-odata-reads-postgresql-sql-in-the-playground.md) on 2026-12-14 (product owner; the story keeps the acceptance cases).

- `GraphQL | OData` tabs above the editor; each tab keeps its own editor text and last result while the page stays open; switching tabs sends no request; only the editor text of each tab is kept in session storage.
- The OData tab edits one free-text line relative to `/odata/` (Monaco single-line model). On connection selection the page fetches `GET /proxy/rdbms-odata/$metadata` with `X-Connection-Id` once per connection and offers entity-set names at the start of the line, property names after `$filter=`, `$orderby=` and `$select=` of the typed set, and the operator snippets `eq ne gt ge lt le and or not in contains startswith endswith`.
- Run sends `GET /proxy/rdbms-odata/<path>` with `X-Connection-Id`, `Accept: application/json;IEEE754Compatible=true`, `Prefer: odata.maxpagesize=<n>` from the page-size field (empty → not sent), `X-Cursor-Columns` from the headers panel when filled, and `X-Dry-Run: true` only while Dry run is on.
- A dry-run response renders in the `sql-preview` widget (SQL, then a parameter table of name, type and native type, then warnings; no grid, no Next page). A real response renders `value` in the `results-table` widget (columns from the first row's keys, `NULL` for null), `@odata.count` when present and the request URL under the grid.
- Next page requests the `@odata.nextLink` mapped to the BFF route by `toProxyPath` (the part after `/odata/` appended to `/proxy/rdbms-odata/`) with the same headers and shows "Page <n>"; changing the path, the connection or the Dry run toggle resets to page 1.
- An OData error body renders as code, message and `target` (no line number); a ProblemDetails body renders its `code` and `detail`.

```ts
// console/src/entities/query/model/odata.ts
export interface ODataRunInput { connectionId: string; path: string; dryRun: boolean; pageSize?: number; cursorColumns?: string }
export type ODataRunResult =
  | { kind: 'dry-run'; sql: string; parameters: { name: string; type: string; nativeType: string }[]; statements: unknown[]; warnings: string[] }
  | { kind: 'page'; rows: Record<string, unknown>[]; count?: number; nextLink?: string; requestUrl: string }
  | { kind: 'error'; code: string; message: string; target?: string; status: number }
export function buildODataHeaders(input: ODataRunInput): Record<string, string>
export function toProxyPath(nextLink: string): string           // "https://gw/odata/orders?$skiptoken=x" → "/proxy/rdbms-odata/orders?$skiptoken=x"
export function parseODataResponse(status: number, body: unknown, requestUrl: string): ODataRunResult  // zod schemas

// console/src/entities/schema/model/csdl.ts
export interface CsdlIndex { entitySets: { name: string; properties: { name: string; type: string }[] }[] }
export function parseCsdl(xml: string): CsdlIndex                  // DOMParser; EntityContainer/EntitySet → EntityType/Property, and
                                                                    // FunctionImport → Function ReturnType → ComplexType/Property for keyless sets (Decision Y13)

// console/src/features/run-query/ — useRunODataQuery() (TanStack Query mutation); console/src/pages/playground/ — tabs, path editor
```

```mermaid
flowchart LR
  T[OData tab: path line + $metadata completion] --> D{Dry run on?}
  D -->|yes| DR[GET /proxy/rdbms-odata/path + X-Dry-Run: true] --> S[sql-preview: SQL, parameter table, warnings]
  D -->|no, default| R[GET without X-Dry-Run] --> G[results-table + count + request URL]
  G -->|@odata.nextLink| N[Next page via toProxyPath] --> G
  DR --> E[errors panel: code, message, target]
  R --> E
```

#### Playground writes (R6)

Contract of [R6 story 4](../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-run-mutations-and-odata-writes-from-the-playground.md) (the story keeps the acceptance cases). Rewritten 2026-12-14 by Decision Y1 (user): the gateway is an automation library, so the console adds no confirmation to any write. The former confirm dialog, typed-name check, dry-run preflight, cancel path and Dry run re-check after a write are removed.

| Rule | Behavior |
|---|---|
| Run a write | A GraphQL mutation (`create…`, `update…`, `delete…`, `upsert…`) or an OData `POST`, `PATCH`, `PUT` or `DELETE` is sent when the developer presses Run, on a sandbox or a production connection alike |
| Dry run | Off by default; while on, the write is sent with `X-Dry-Run: true` and only the SQL preview shows. Turning it on or off is the developer's choice; the console never changes it after a run |
| Connection label | The connection name and dialect stay visible in the run bar; they never block (the environment badge is roadmap, Decision Z2) |
| OData input | Method selector (`GET`, `POST`, `PATCH`, `PUT`, `DELETE`) and a JSON body editor for `POST`, `PATCH` and `PUT`; optional `Prefer` (`return=minimal` / `return=representation`) and the conditional headers of [04 preconditions](04-odata.md#conditional-requests-if-match-and-if-none-match) in the headers panel |
| Write result | GraphQL: `affectedRows` and the returned `items`; OData: status, `Location` / `OData-EntityId` and the returned entity, or "204 No Content" |
| Write errors | The errors panel shows the code and message; `write-limit-exceeded` also shows `limit` and `affected` (GraphQL `extensions`, OData error instance annotations, [04 errors](04-odata.md#errors)) |
| Retry | A failed create is not retried by the console; the developer decides whether to run it again ([04 idempotency](04-odata.md#idempotency-of-creates)) |

```ts
// console/src/features/run-query/model/write.ts
export type WriteKind = 'insert' | 'update' | 'delete' | 'upsert'
export function isWrite(tab: 'graphql' | 'odata', input: { document?: string; method?: string }): boolean
export function writeKind(tab: 'graphql' | 'odata', input: { document?: string; method?: string }): WriteKind | null
// console/src/pages/playground/ — OData method selector + body editor; no confirm dialog component
```

```mermaid
flowchart TD
  A[Run] --> B{Dry run on?}
  B -->|yes| DR[Send with X-Dry-Run: true → SQL preview]
  B -->|no, default| R[Send real request]
  R --> W{Was a write?}
  W -->|yes| WR[Write result: affectedRows and items, or status + Location]
  W -->|no| Z[Results table]
  R -->|error| E[Errors panel: code, message, limit and affected]
```

### MCP install

**Roadmap, not in this plan (Decision Z2, user, 2026-12-14).** The MCP install page moves with MCP to the [MCP agent access](../../../docs/ProductRoadmap.md#mcp-agent-access) roadmap item; its design is kept unchanged below. Its "R7" references mean the former R7 epic.

The key list shows name, created, last used and Revoke. "New key" shows the secret once. Recipe tabs reuse the dashboard-v2 pattern (`/config/workspaces/dashboard-v2/src/entities/mcp4retail/lib/recipes.ts`, `McpSetupPage.vue`) with the API-key header ([07](07-mcp.md)).

Screens and states (moved from [R7 story 4](../../initiative-data-gateway-roadmap/tickets/epic-gw-mcp-agent-access/tickets/story-mcp-install-page.md), 2026-12-14; contracts in [07 MCP info and recipes](07-mcp.md#mcp-info-and-recipes-r7-story-4)):

| Part | Content and states |
|---|---|
| Header | System mode `Badge` and the sentence of the [07 rule](07-mcp.md#execution-rule-system-mode--connection-environment): sandbox "Agents can execute on sandbox connections only"; production "Agents can execute on sandbox and production connections" |
| Key list | `entity-list` widget over `/system/mcp-keys`: name, prefix, created, last used, allowlist count, a `Revoked` badge; **Revoke** asks "Revoke <name>? Agents using this key stop working immediately." before `DELETE` |
| New key sheet | Name (1–100 characters, inline "Name is required") and an optional connection multi-select; a `ValidationProblem` shows its field errors and keeps the sheet open. On 201 the page shows the full key once in a read-only field with **Copy** and the notice "This key is shown once. Store it in your agent's configuration now.", and fills it into every recipe |
| Key memory | The key lives only in the page component's memory: never in local storage, session storage, the URL, the TanStack Query cache (`gcTime: 0`, data cleared after reading) or logs. After reload or navigation the recipes show `<your-key>` |
| Server name | Defaults to `serverName`; an invalid value shows an inline error and the recipes keep the last valid name; the chosen name (never the key) is kept in local storage |
| Recipe tabs | Tab order and snippets from [07](07-mcp.md#mcp-info-and-recipes-r7-story-4); Claude Code, Codex and Other have **Copy**; the four web clients show "Needs SSO — coming later" and no snippet |

## beehexa.design mapping (strict)

| Need | beehexa.design source | Use |
|---|---|---|
| Tokens | `@beehexa/design-tokens` (CSS variables, scrollbars) | `app/styles`, imported first in `main.ts` (control-center `main.ts` pattern) |
| Components | `@beehexa/shadcn-vue` package; use the registry (`shadcn-vue add`) only when the app must own a component (`packages/shadcn-vue/README.md`) | All UI primitives; no Ant Design Vue |
| Rules | `@beehexa/design-rules`; `scripts/design-system.mjs check` in CI (codebase digest) | Lint gate |
| Frame | Header, side navigation, page header, side panel (`/config/workspaces/beehexa.design/src/content/foundations/styles/layout/app-frame.mdx`) | `widgets/app-frame` |
| Table usage | Selected-row rule D24, badge for row status (codebase digest) | `widgets/entity-list`, results table |
| Editor | `editor` tokens + Shiki code block + `ResizablePanel` from `@beehexa/vue-components` | Playground split panes, Monaco theme |
| Diagrams | `@beehexa/mermaid-tokens` | Schema relationships view |
| Versions | Same version for every `@beehexa/*` package (README rule) | `package.json` |

## No IAM

| Item | Behavior now | Later |
|---|---|---|
| Console login | None; network access = full access | SSO through `hexasync.bff` (`SSO_*` in `general.env`) |
| Control plane | Same port; reachable only on the cluster network through the BFF (ingress exposes no gateway path in release 1; `/mcp` only when MCP returns) | Role-based |
| MCP (roadmap, Decision Z2) | API key | OAuth PKCE |
| UI footer | Shows store provider, gateway version and "No authentication — trusted network only" | |

## Notes

- Decision: 2026-12-14 (Decision P4, user). The `sensitivity` annotation field is removed from the schema explorer: data sensitivity and masking are deferred; `hidden` stays. Write errors show `write-limit-exceeded` with its limit and affected count. (The P4 write-cap fields of the policy form are removed by Decision P5.)
- Decision: 2026-12-14 (Decision P5, user). The connection detail read-only policy view (Decision Y8) has no write-cap fields: every write is limited to 1,000 rows by a core constant. Write errors still show `write-limit-exceeded` with `limit` and `affected`.
- Decision: 2026-12-14 (Decision Y1, user: the gateway is an automation library; "people who install this library, open the configuration page and pick production for a connection: that is the start, no confirmation"). No confirmation step exists for any data write, connection environment change or system-mode switch in the console: the playground write confirm dialog, its typed-name check, dry-run preflight, cancel path and Dry run re-check, the environment-change confirmation and the system-mode modals (typed `PRODUCTION`, simple confirm) are removed. Dry run is an opt-in toggle, off by default and never turned on by the console. Environment and system-mode badges stay as display only. The non-data confirmation "Revoke <name>?" on MCP keys is unchanged.
- Decision: 2026-12-14 (Decision Y8, user). The connection detail shows the policy read-only; the policy form is deferred and the policy is changed through the API.
- Decision: 2026-12-14 (Decision Y11, architect; divergences from the E01–E02 and E04 refinements). The Connect drawer lists the six scheduled dialects in Decision O1 order without Oracle; the setup wizard marks MariaDB experimental like [00](00-system-store-and-bootstrap.md#flagged-store-providers-r7); the row action is **Retest**.
- Decision: 2026-12-14 (Decision Y13, architect R&D; PR review finding 1). `parseCsdl` also indexes keyless sets, which the CSDL now declares as a function import returning a complex type collection ([04 EdmModel](04-odata.md#edmmodel-from-snapshot)).
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). Release 1 has seven pages; the Pages table names the U-slices of the spine (former R-slices in parentheses) and marks the MCP install page roadmap. The system-mode bar placeholder and switch, the environment radio, tag and MCP-executable badge, the `/{id}/environment` call and the playground environment and system-mode badges are roadmap with MCP; the playground run bar shows the connection name and dialect. The Connect drawer lists PostgreSQL (U3, reference) and Firebird (U9) only; the setup wizard offers SQLite, PostgreSQL, SQL Server and an experimental Firebird card, and the MySQL and MariaDB store cards are roadmap (Decision Z3). Ingress exposes no gateway path in release 1.
- Decision: 2026-12-14 (architect r16). The Schema navigation entry opens the route `/schema`, a connection chooser that needs no selected connection: "Arrives in U4 — Schema" before U4, then the saved connections (name and dialect), or "No connection yet" with a link to Connections; picking a connection opens `/connections/:id/schema` (closes the story 17.2 open question; built in U4 by story 20.3). The App frame row for the system-mode bar placeholder is removed (roadmap with MCP, Decision Z2); the [System mode switch](#system-mode-switch) section keeps the roadmap design. The Connect flow's step 1 summary shows the returned server version and capabilities (closes the story 25.1 open question); the connection detail page does not list capabilities in release 1.
