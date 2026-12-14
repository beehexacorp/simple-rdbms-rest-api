# Simple RDBMS data gateway

**Status: planned.** No gateway code ships yet. This page describes the intended behavior by bounded context and capability so readers can find where each capability will be documented. Each capability moves from "Planned" to "Available" with its API contract when its delivery slice ships. Back to the [documentation index](../README.md).

Delivery runs in nine slices, and each one ends with something a person can see, click and test in the console (plan updated 2026-12-14). The shared query pipeline is designed first: GraphQL and OData requests are translated once, checked, and turned into SQL by one generator, with each database added as a dialect adapter. Each part is then built inside the first slice that shows it:

| # | Slice | What you can do in the console when it ships |
|---|---|---|
| U1 | Console shell and gateway health | Open the console and see whether the gateway is reachable |
| U2 | System store, key ring and settings | See the store and key ring status, switch the store, edit settings |
| U3 | Connect to PostgreSQL | Test, save, find, edit, retest and delete PostgreSQL connections |
| U4 | Analyze and annotate a PostgreSQL schema | Analyze a database, browse tables and columns, add notes, enum values and hidden columns |
| U5 | Preview PostgreSQL SQL in the playground | Write GraphQL or OData with completion and see the generated SQL without touching the database (dry run) |
| U6 | Read and page PostgreSQL rows | Run reads and page with **Next page** |
| U7 | Write PostgreSQL rows from the playground | Create, update, delete and upsert rows |
| U8 | Monitor connections and background jobs | See connection health, schema drift and job runs; edit and run jobs |
| U9 | Firebird end to end | Do all of the above on a Firebird database |

Databases in this plan: PostgreSQL first (the reference dialect), then Firebird. SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012 and later, and SQL Server 2008 / 2008 R2 are on the [Product Roadmap](../ProductRoadmap.md#further-dialect-adapters); Oracle is set aside. Agent access through MCP is also on the [Product Roadmap](../ProductRoadmap.md#mcp-agent-access).

The gateway is a .NET 10 service in `gateway/`, with a console (hexasync.bff + Vue 3.5) in `console/`. The legacy REST API in `src/SimpleRDBMSRestfulAPI` is unchanged. Hard limits: 1,000 rows per page and 30 s per command; every write (insert, update, delete, upsert) is limited to 1,000 rows; a larger insert is rejected, and a larger update, delete or upsert is rolled back, with `write-limit-exceeded`. Not in this release: audit, telemetry, rate limiting, blacklist, IAM (no login; install on a private network for authorized people).

```mermaid
flowchart LR
  SA[System Administration] --> CM[Connection Management]
  CM --> DA[Data Access]
  SC[Schema Catalog] --> DA
  SA -.roadmap.-> AA[Agent Access — roadmap]
  CM -.roadmap.-> AA
  AA -.roadmap.-> DA
  UI[Console] -.-> SA & CM & SC & DA
```

## System Administration

Owns the gateway's own system store, the machine-bound key ring and runtime settings.

| Capability | Behavior | Status |
|---|---|---|
| Start with zero config | First start creates and migrates a SQLite store in the data directory and serves health checks | ⏳ Planned (U2) |
| Configure the system store | Test a PostgreSQL or SQL Server store, migrate it and save it; applies on restart, with manual rollback; no data copy. A Firebird store is experimental until it is verified (U9) | ⏳ Planned (U2) |
| Protect secrets | Key ring outside the store, bound to the machine; startup canary. After a key mismatch the gateway still starts and only the affected connections need their credentials re-entered (no export/import bundle) | ⏳ Planned (U2, U3) |
| Manage settings | Search, filter and page settings; update with validation | ⏳ Planned (U2) |
| Run background jobs | Scheduled checks and cleanup, editable without restart; run history | ⏳ Planned (U8) |

## Connection Management

Owns target connections: encrypted string, dialect, version, capabilities, tags and policy.

| Capability | Behavior | Status |
|---|---|---|
| Test a connection string | Returns version and capabilities without saving, or a categorized failure reason | ⏳ Planned (U3) |
| Save and manage connections | Create, read (redacted), replace, retest, delete | ⏳ Planned (U3) |
| Find connections | Full-text search, advanced AND/OR filter, cursor pages | ⏳ Planned (U3) |
| Set policy | Page and timeout limits, writes and count opt-in, through the API; the console shows them read-only | ⏳ Planned (U3) |
| Connect each dialect | PostgreSQL first, then Firebird: test, save and detect version and capabilities. Other databases are on the roadmap | ⏳ Planned (U3 PostgreSQL, U9 Firebird) |
| Monitor connection health | Advisory health conditions kept current by background checks | ⏳ Planned (U8) |

## Schema Catalog

Owns schema snapshots and annotations that every projection reuses.

| Capability | Behavior | Status |
|---|---|---|
| Analyze a schema | Versioned, hashed snapshot with a diff summary; background drift check. Each dialect reads its own catalog and maps its native types | ⏳ Planned (U4 PostgreSQL, U8 drift check, U9 Firebird) |
| Annotate tables and columns | Notes, enum values, hidden; history and revert; searchable | ⏳ Planned (U4) |
| Publish SDL and CSDL | GraphQL SDL and OData CSDL per connection | ⏳ Planned (U5, with each dialect's type mapping) |

## Data Access

Owns the single-table query pipeline: GraphQL/OData → QueryIR → parameterized dialect SQL → cursor pages.

| Capability | Behavior | Status |
|---|---|---|
| Read through GraphQL | `filter` / `orderBy` with `eq neq gt gte lt lte contains notContains startsWith endsWith isNull in`, `and` / `or`; dry run returns the SQL without touching the database | ⏳ Planned (U5 dry run, U6 reads on PostgreSQL; U9 Firebird) |
| Page with cursors | Signed keyset cursors; no duplicate or skipped rows | ⏳ Planned (U6) |
| Read through OData | `$filter`, `$orderby`, `$select`, `$top`, `@odata.nextLink` | ⏳ Planned (U5 dry run, U6 reads on PostgreSQL; U9 Firebird) |
| Write rows | GraphQL create/update/delete with a non-empty filter; OData by key | ⏳ Planned (U7 PostgreSQL, U9 Firebird) |
| Upsert rows | Insert or update by key in each dialect's native form: PostgreSQL `INSERT … ON CONFLICT`, Firebird `UPDATE OR INSERT … MATCHING` | ⏳ Planned (U7 PostgreSQL, U9 Firebird) |

## Agent Access

**Roadmap — not in this plan** ([MCP agent access](../ProductRoadmap.md#mcp-agent-access)). Would own the MCP endpoint, MCP API keys, the system mode and the execution rule that uses each connection's environment.

| Capability | Behavior | Status |
|---|---|---|
| Learn and validate | Schema, query guide, validate with SQL preview, annotate — on any connection | 🗺️ Roadmap |
| Execute | Allowed only when the connection is sandbox or the system mode is production | 🗺️ Roadmap |
| Install an agent | Issue an API key and copy a client recipe | 🗺️ Roadmap |

## Console

Consumes all contexts; holds no business rules. Built with `@beehexa/shadcn-vue`, TanStack Query and beehexa.design tokens and rules.

| Page | Purpose | Status |
|---|---|---|
| App shell | Layout, navigation, health | ⏳ Planned (U1) |
| Setup wizard and settings | Configure the system store, key ring status, settings | ⏳ Planned (U2) |
| Connections | List, search, filter, create, test, retest; health monitor | ⏳ Planned (U3; health monitor U8; Firebird U9) |
| Schema explorer and background jobs | Tables, columns, notes, analyze, SDL and CSDL; job schedules and runs | ⏳ Planned (U4, U5; jobs U8) |
| Playground | Write and dry-run GraphQL/OData, then run reads with next page, then writes | ⏳ Planned (U5, U6, U7) |
| MCP install | Keys and client recipes | 🗺️ Roadmap ([MCP agent access](../ProductRoadmap.md#mcp-agent-access)) |
