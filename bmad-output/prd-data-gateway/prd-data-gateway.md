---
title: "Simple RDBMS data gateway — initiative PRD"
template: prd
label: "Initiative PRD"
version: 1.5.0
status: draft
created: "2026-12-14"
updated: "2026-12-14"
sources:
  - ../product-brief-data-gateway/product-brief-data-gateway.md
  - ../brainstorm-data-gateway/ideas.md
  - ../arch-data-gateway/arch-data-gateway.md
  - ../spec-data-gateway/spec-data-gateway.md
  - ../arch-data-gateway/detail-design/01-connections.md
  - ../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md
  - ./validation-report-prd-data-gateway.md
---

# Simple RDBMS data gateway — initiative PRD

**Answer first.** The data gateway gives integration developers and AI agents single-table, parameterized access to customer relational databases through GraphQL, OData and MCP, with no raw SQL. Three pass/fail key results grade it: zero-config start, paging with no duplicate or skipped rows, and no agent execution on production while the system is in sandbox mode. Sixteen epics deliver it: seven UI-first slices (R1–R7), one core pipeline epic and eight dialect pack epics. The first epic is **E01 Console shell and BFF**.

## Table of Contents

| Section | Search cues |
|---|---|
| [Problem and users](#problem-and-users) | legacy raw SQL, integration developer, AI agent, operator |
| [OKRs](#okrs) | OKR-1 zero-config start, OKR-2 paging, OKR-3 sandbox rule |
| [Scope and non-goals](#scope-and-non-goals) | dialects, supported minimum, later plan, out of scope, legacy unchanged |
| [Invariants](#invariants) | INV-1…INV-27, write limit 1,000 rows, identity keys, dry run, Real-DB tests |
| [Shared nouns and seams](#shared-nouns-and-seams) | connection, system mode, snapshot, cursor token, dialect pack, BFF, MCP |
| [Journeys](#journeys) | UJ-1…UJ-5 |
| [Capabilities Matrix](#capabilities-matrix) | CAP-1…CAP-13, old FR/NFR id map |
| [Epic map](#epic-map) | E01…E16, delivery order, first epic |
| [Deferred decisions and risks](#deferred-decisions-and-risks) | OQ-1…OQ-7, whole-initiative risks |
| [Assumptions](#assumptions) | unconfirmed inferences |

## Problem and users

**Reader and inputs.** This PRD is for the product owner who slices the epics, the architect and the coding agents that build them. It builds on the [product brief](../product-brief-data-gateway/product-brief-data-gateway.md), the [brainstorm decisions D1–D13](../brainstorm-data-gateway/ideas.md), the [architecture spine](../arch-data-gateway/arch-data-gateway.md) and its [decisions log](../arch-data-gateway/arch-data-gateway.md#decisions-log) (Decisions N, O1–O3, P1–P4, Decision P5 and the 2026-12-14 planning decisions). The [specification index](../spec-data-gateway/spec-data-gateway.md) routes each capability to its canonical contract.

**Problem.** The legacy Simple RDBMS REST API executes caller SQL after a regex check. Its obsolete controllers point to `/graphql` and `/odata`, but neither endpoint exists. Integration developers and AI agents need schema knowledge and safe, paged, single-table access to customer databases without sending raw SQL. AI agents have the problem worst: without a schema they guess, and without a guard they can execute on a production database.

**What this is.** A new .NET 10 service, `beehexa.rdbms.gateway`, with a Vue console (`rdbms-console`, behind `hexasync.bff`) and an MCP endpoint. It ships from the `simple-rdbms-rest-api` repository beside the legacy API, which stays unchanged. The gateway stores connections encrypted on the machine, learns each schema and compiles single-table GraphQL and OData requests into parameterized SQL with cursor pages. The product brief sets it as priority 1 (approved 2026-12-12).

| User | Job |
|---|---|
| Integration developer | Saves connections, analyzes schemas and reads and writes tables in the console and through `/graphql` and `/odata` |
| Integration app | Calls `/graphql` and `/odata` with a connection id to read and write rows |
| AI agent | Learns the schema, dry-runs queries and executes through MCP only where the system mode allows |
| Operator | Installs the gateway, chooses the system store and sets the system mode |

Non-users: anyone outside the private install. The gateway runs for authorized people on a trusted network; IAM is in a later plan.

## OKRs

**Objective — Safe single-table access from the first start.** Developers and agents read and write customer databases through one gateway, with no raw SQL, from the first run.

Each key result is pass/fail and is verified by tests (user decision 2026-12-14). The template's Passable, Good and Excellent bands are not used.

| ID | Key result | Today | Verified by | Read when | Epics |
|---|---|---|---|---|---|
| **OKR-1 — Zero-config start** | The first run with no environment variables creates the SQLite store, runs the migrations and serves the console. | No gateway exists | Start test on an empty data dir: health shows `provider=sqlite, source=default`, every migration is applied, and a Playwright test loads the console through the BFF | E02 acceptance; every release build | E01, E02 |
| **OKR-2 — Paging with no duplicate or skipped rows** | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once. | The legacy API has no cursor paging | Contract tests: 1,003 rows with duplicate sort keys return each id once; OData `@odata.nextLink` pages equal GraphQL pages; golden seek SQL per dialect with mocked drivers. Same-rows checks on real databases go to the [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md) | E06 acceptance; each dialect pack's Read SQL story | E02, E03, E06, E09–E15 |
| **OKR-3 — No agent execution on production in sandbox mode** | While the system mode is `sandbox`, no MCP tool executes SQL on a connection whose environment is `production`. | The legacy API has no agent guard | Server-side tests for each MCP sample, execute and mutate tool: production connection refused in sandbox mode; sandbox connection allowed; production mode allows both | E08 acceptance | E02, E04, E08 |

Counter-checks, each drawn from an existing requirement [ASSUMPTION: the user has not reviewed these as counter-checks]:

- OKR-1 is kept honest by the key ring and canary check on that same first start (CAP-3).
- OKR-2 is kept honest by the page-size limit (INV-5): no test passes by returning one large page.
- OKR-3 is kept honest by the MCP learn, validate and annotate tools, which stay allowed on every connection (CAP-12).

## Scope and non-goals

<a id="out-of-scope-later-plan"></a>

**In now**

- Connection management, schema learning and annotations, single-table reads and writes (insert, update, delete, upsert) through GraphQL and OData, MCP for agents, background monitoring, the system store and the console.
- DML only, one table per request: no joins, no DDL, no stored procedures, no raw SQL.
- Dialects in Decision O1 order, latest server version first, each in one dialect pack epic:

| O1 order | Dialect | Supported minimum | Epic |
|---|---|---|---|
| 1 (reference) | Firebird | 3.0 | E09 |
| 2 | SAP SQL Anywhere | 17 | E10 |
| 3 | PostgreSQL | 12; 19 is the first acceptance target (Decision P3) | E11 |
| 4 | MySQL | 8.0.19 | E12 |
| 5 | MariaDB | 10.5 | E13 |
| 6 | SQL Server 2012+ | 2012 (major 11) | E14 |
| 7 | Other engines installable on Linux that are in this list | none today | — |
| 8 | SQL Server 2008 / 2008 R2 | 2008 (major 10) | E15 |
| — | Oracle | ignored for now (Decision O1); placeholder only | E16 |

Source of the minimums: [01 Connections, error-code row `server-version-unsupported`](../arch-data-gateway/detail-design/01-connections.md).

**Later, each with what brings it in**

| Item | Trigger |
|---|---|
| Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests and connections | A later plan |
| Per-connection write caps and any write ceiling (deferred by Decision P5) | The user brings them back (OQ-1) |
| Oracle dialect | The user brings Oracle back (OQ-5) |
| Joins, aggregates, `$expand` | A new requirement |
| Older dialect versions (Oracle 11g, Firebird 2.x, SQL Server 2005 and earlier, SQL Anywhere below 17) | A later plan |
| Passphrase export and import bundle, store-copy job, data migration across machines | A requirement to move data between machines or stores |
| Multi-instance deployment | Load evidence |
| GraphQL introspection endpoint | A customer asks for tool compatibility |
| Total count by default | Performance evidence |

**Out of scope for this initiative**

- SQL Safety: the SQL Safety analyzers and any SQL inspector hook in the gateway (a separate plan for the legacy SQL endpoints, Decision Z1).
- PII and data sensitivity: the `sensitivity` annotation, masking of MCP results and PII ordering rules (Decision P4). The `hidden` annotation stays.
- Database environment setup: the plan holds no task to install, download, start or administer database servers, containers or VMs (Decision O2). DevOps prepares each environment.

**What stays, what changes**

| Part | Status |
|---|---|
| Legacy REST API under `src/SimpleRDBMSRestfulAPI` | Stays unchanged, apart from the existing `[Obsolete]` markers |
| `gateway/` (backend) and `console/` (frontend) | Added |
| Legacy deployment and its callers | Must not change |

**Size.** Sixteen epics, eight of them dialect packs, is an ambitious first delivery. Candidates that could wait for a later release are listed as OQ-2; nothing is cut here.

## Invariants

Every epic inherits these rules. Each rule is pass/fail. Detail and checks live in the owning epic, except where a check is named.

**SQL generation**

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`. The validated row count in `LIMIT`, `TOP` or `FETCH` is the only literal.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-3 — One table, no raw SQL:** The gateway shall execute only SQL that the core pipeline compiles from a single-table request.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-5 — Page size:** IF a request asks for more than 1,000 rows per page or more than the connection's `maxPageSize`, THEN the gateway shall reject the request with `page-size-exceeded`. The gateway never clamps the size.
- **INV-6 — Native type binding:** The dialect pack shall bind each parameter by the column's native type. The gateway returns a decimal beyond the .NET `decimal` range as a string.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.

**Writes**

- **INV-8 — Insert write limit (Decision P5):** IF an insert carries more than 1,000 rows, THEN the gateway shall reject the insert with `write-limit-exceeded` before it generates any SQL.
- **INV-9 — Affected-row write limit (Decision P5):** IF an update, delete or upsert affects more than 1,000 rows, THEN the gateway shall roll back that write. The response code is `write-limit-exceeded`. The limit is one fixed value for every database write, through every plane.
- **INV-10 — Bounded writes:** IF a GraphQL update or delete has an empty filter, THEN the gateway shall refuse the write with `unbounded-write`.
- **INV-11 — Read-only views:** IF a write targets a view or a table without a primary key, THEN the gateway shall refuse the write.
- **INV-12 — Generated identity keys (Decision P3):** WHEN an insert or upsert omits an identity or generated primary key, the gateway shall let the database generate the key. An upsert that omits a single-column identity primary key acts as an insert.
- **INV-13 — Supplied identity keys (Decision P3):** WHEN an insert or upsert supplies an identity or generated primary key, the gateway shall write the supplied value.
- **INV-14 — Refused key override:** IF the database refuses a supplied identity key, THEN the gateway shall answer `identity-override-denied` (403).
- **INV-15 — Dry run:** IF a request carries `X-Dry-Run: true`, THEN the gateway shall return the compiled SQL without any call to the target database.

**Agents and control**

- **INV-16 — System-mode execution rule:** IF the system mode is `sandbox` and the connection environment is `production`, THEN the gateway shall refuse each MCP sample, execute and mutate tool call. This is the pass condition of OKR-3.
- **INV-17 — Advisory health:** The gateway shall not use connection health to allow or refuse an operation.
- **INV-18 — One operation per endpoint:** Each control-plane endpoint shall perform one operation without server-side chaining. The console orchestrates test → save → analyze.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-20 — One error registry:** The gateway shall take every error code from the single [error-code registry](../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry). Envelopes: RFC 9457 ProblemDetails on `/api/v1`, `errors[].extensions.code` on GraphQL, the OData error body on OData.

**Operations**

- **INV-21 — Background load bound:** The background jobs shall keep target load within these defaults: health check every 5 min or slower, drift check every 60 min or slower, one cheap query per check, concurrency of 16 or fewer, timeout of 30 s or less, exponential backoff and a per-connection disable. *Check:* a fake clock and a mocked driver over 100 connections assert concurrency ≤ 16, the stagger and the backoff. Real-load claims go to the [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md).
- **INV-22 — Store outage:** IF the system store is unavailable, THEN the data plane shall serve from its in-process read-through cache. A request that needs an uncached entry gets 503 `store-unavailable`.
- **INV-23 — One instance, one port:** The gateway shall run as one instance on one port behind `hexasync.bff`. The ingress exposes only `/mcp`.
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.
- **INV-25 — Legacy unchanged:** The data gateway work shall not change or reference the legacy service under `src/SimpleRDBMSRestfulAPI`, apart from the existing `[Obsolete]` markers.

**Testing**

- **INV-26 — Spec-first tests:** The default test command shall run without any database. Each dialect is implemented from its official specification and verified by golden SQL and mocked drivers.
- **INV-27 — Real-database tests (Decision O2):** A real-database test shall run only on a DevOps-provided environment that the user designates. IF a real-database test creates resources, THEN the test owner shall remove every resource before the result counts. The test report names each removed resource and how the removal was confirmed. Real-database tests are opt-in (`[Trait("Category","RealDb")]`) and a missing environment never blocks a story.

## Shared nouns and seams

| Noun | What it is | Major states | Record held by |
|---|---|---|---|
| Connection | A saved target database: dialect, encrypted connection string, environment and policy (page size, timeout, writes and count opt-in) | `untested`, tested; credentials readable or not | System store |
| Connection environment | `sandbox` or `production`, set by the user per connection | `production` by default | Connection |
| System mode | Global `sandbox` or `production` setting | `sandbox` by default | System store settings |
| System store | The gateway's own metadata database, separate from the data plane | SQLite by default; PostgreSQL and SQL Server verified; MySQL, MariaDB and Firebird flagged experimental | `{dataDir}` and `system.env` |
| Key ring and canary | Machine-bound keys that encrypt secrets, with a startup self-test | `match`, `mismatch` | `{dataDir}/keys`; canary in the system store |
| Analyze run | One analysis of a connection's schema | `pending`, `running`, `succeeded`, `failed` | System store |
| Schema snapshot | Versioned, hashed catalog of a connection; the single source for validation, SDL, CSDL, MCP and the console | One version per change | System store |
| Annotation | Note, enum or hidden flag on a table or column, with author (`user`, `agent`, `import`) and history | Versions | System store |
| Health condition | Advisory conditions `CredentialsReadable`, `Reachable`, `Analyzed`, `SchemaCurrent`, `AnnotationsValid` | `true`, `false`, `unknown` | System store |
| Cursor token | HMAC-signed keyset position for data-plane and system-entity pages | valid, expired, tampered | The caller (stateless) |
| QueryIR | The dialect-neutral model of one single-table request | — | In process (core pipeline) |
| Dialect pack | The only per-dialect code: connect, syntax, schema reader, type mapper, error mapper | scheduled, placeholder | Gateway code |
| Error code | One code with its HTTP status and message | — | [Error-code registry](../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry) |
| Real-DB claim | A claim that still needs a real database | open, verified | [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md) |

```mermaid
erDiagram
  CONNECTION ||--o{ ANALYZE_RUN : "is analyzed by"
  ANALYZE_RUN |o--o| SCHEMA_SNAPSHOT : produces
  CONNECTION ||--o{ SCHEMA_SNAPSHOT : versions
  CONNECTION ||--o{ ANNOTATION : carries
  CONNECTION ||--o{ HEALTH_CONDITION : "reports"
  CONNECTION }o--|| DIALECT_PACK : uses
  SCHEMA_SNAPSHOT ||--o{ CURSOR_TOKEN : "binds (schema hash)"
```

Analyze runs are moved by E05 (orchestration and stall reaper) and by each dialect pack's Analyze story:

```mermaid
stateDiagram-v2
  [*] --> pending
  pending --> running
  running --> succeeded
  running --> failed
  pending --> failed : stuck, reaped
  running --> failed : stalled or restart (interrupted-by-restart)
```

**Seams**

| System or contract | What crosses | Owner of the other side |
|---|---|---|
| Customer databases (data plane) | Parameterized single-table SQL, catalog queries, health and drift checks | The customer |
| DevOps database environments | Connection details for designated real-database tests | DevOps, handed over by the user |
| `hexasync.bff` 1.10.44 | `/proxy/rdbms/**` → gateway `/api/**` | HexaSync platform |
| AI agent clients | MCP streamable HTTP at `/mcp` with an API key | The agent's operator |
| Integration apps | `/graphql` and `/odata` with a connection id | The integrator |
| beehexa.design packages | Console components, tokens and rules | Beehexa design system |
| Legacy REST API | Nothing; its obsolete controllers point to the gateway | Legacy service (unchanged) |

```mermaid
flowchart LR
  Dev[Integration developer] --> BFF[hexasync.bff + console]
  BFF -->|/proxy/rdbms/**| GW[beehexa.rdbms.gateway]
  App[Integration app] -->|/graphql, /odata| GW
  Agent[AI agent] -->|/mcp + API key| GW
  GW --> Store[(System store)]
  GW -->|parameterized SQL| DB[(Customer databases)]
  DevOps[DevOps environments] -.designated real-DB tests.-> GW
  Legacy[Legacy REST API] -.obsolete pointer.-> GW
```

## Journeys

**UJ-1 — Operator starts the gateway.** An operator starts the gateway with no environment variables and gets a running console in sandbox mode.

| Step | Capability | Epic |
|---|---|---|
| Start with no environment variables; the SQLite store is created and migrated | CAP-2 | E02 |
| Key ring loads and the canary is verified | CAP-3 | E02 |
| Open the console through the BFF and see health | CAP-1 | E01 |
| Optionally switch the store in the setup wizard; it applies on restart | CAP-2 | E02 |
| Set the system mode | CAP-4 | E02 |

**UJ-2 — Developer connects a database and pages a table.** An integration developer connects a Firebird database in the console and pages a table through GraphQL with no duplicate or skipped rows.

| Step | Capability | Epic |
|---|---|---|
| Press Connect: the console runs test → save → analyze | CAP-6, CAP-7, CAP-13 | E04, E05, E09 |
| Browse the schema explorer and annotate columns | CAP-7 | E05 |
| Build a query in the playground with Dry run on, then run it | CAP-10 | E06 |
| Fetch the next page with the cursor | CAP-10 | E03, E06 |

**UJ-3 — Integration app writes rows.** An integration app creates, updates, deletes or upserts rows of one table.

| Step | Capability | Epic |
|---|---|---|
| Send a GraphQL mutation or an OData key-addressed request | CAP-11 | E07 |
| The core pipeline validates limits and identity keys, then compiles the dialect's write SQL | CAP-9, CAP-13 | E03, E09–E15 |
| Receive the written rows or a registry error code | CAP-11 | E07 |

**UJ-4 — Agent learns and executes under the system-mode rule.** An AI agent learns a schema, dry-runs a query and executes only where the system mode allows.

```mermaid
flowchart TD
  A[Agent calls MCP learn tools] --> B[Agent dry-runs with rdbms_validate_query]
  B --> C{Execute or mutate tool call}
  C --> D{System mode = production<br/>or connection environment = sandbox?}
  D -->|yes| E[Gateway executes through the core pipeline]
  D -->|no| F[Gateway refuses the call]
```

Capabilities: CAP-12 (E08), CAP-4 (E02), CAP-9 (E03).

**UJ-5 — Operator watches connection health.** An operator sees each connection's health and one recommended action.

| Step | Capability | Epic |
|---|---|---|
| Background checks keep `Reachable` current | CAP-8 | E05 |
| The drift check marks `SchemaCurrent=false` and recommends Refresh | CAP-8 | E05 |
| The operator re-runs analyze from the console | CAP-7 | E05 |

## Capabilities Matrix

Each functional and non-functional requirement id of the earlier register maps to these ids in the [requirement id map](requirement-id-map.md).

| ID | Capability | Owning Epics | OKRs Moved |
|---|---|---|---|
| CAP-1 | **Console shell and health:** gateway skeleton, health API, BFF proxy, console shell with navigation and system-mode bar | E01 | OKR-1 |
| CAP-2 | **System store:** zero-config SQLite start, restart-only store switch, flagged store providers | E02, E08 | OKR-1 |
| CAP-3 | **Machine-bound secrets:** key ring, canary, key-mismatch flag and credential recovery | E02, E04 | OKR-1 |
| CAP-4 | **System mode and settings** | E02 | OKR-3 |
| CAP-5 | **System-entity lists:** full-text search, advanced filter, order and cursor pages | E02, E04, E05, E08 | OKR-2 |
| CAP-6 | **Connection management:** test, save, manage, environment, policy, health conditions, console Connect stepper | E04, E05 | OKR-3 |
| CAP-7 | **Schema learning:** analyze runs, versioned snapshots, annotations, GraphQL SDL and OData CSDL | E05, E09–E15 | — |
| CAP-8 | **Background monitoring:** job engine and management, health check, drift check, stall reaper | E05 | — |
| CAP-9 | **Core pipeline:** GraphQL/OData → QueryIR → validator → base SQL generator → executor, dialect-pack registry | E03 | OKR-2 |
| CAP-10 | **Table reads:** GraphQL and OData reads, keyset cursor pages, dry run, playground | E03, E06, E09–E15 | OKR-2 |
| CAP-11 | **Table writes:** create, update, delete and upsert through GraphQL and OData | E03, E07, E09–E15 | — |
| CAP-12 | **Agent access:** MCP learn, validate, annotate, sample, execute and mutate tools, MCP keys, install page | E08 | OKR-3 |
| CAP-13 | **Dialect packs:** connect, analyze, read SQL and write SQL per dialect, latest version first, supported minimum per dialect | E09–E15 (E16 placeholder) | OKR-2 |

## Epic map

The 16 epics live under one [initiative-data-gateway](../initiative-data-gateway/initiative-data-gateway.md) container (Decision Q1, moved 2026-12-14); its [board and sprint order](../initiative-data-gateway/sprint-plan.md) come from `tickets.py`. Order: R1 → R2 → R3 → R4 → R5 → R6 → R7, with the core pipeline after R1 story 1, in parallel with R2, and before R3; the dialect packs follow Decision O1 order after the core pipeline's contracts story.

```mermaid
flowchart LR
  E01[E01 Console shell] --> E02[E02 System store]
  E01 --> E03[E03 Core pipeline]
  E02 --> E04[E04 Connections]
  E03 --> E04
  E04 --> E05[E05 Schema and monitoring]
  E05 --> E06[E06 Query]
  E06 --> E07[E07 Mutations]
  E07 --> E08[E08 MCP and remaining]
  E03 --> E09[E09 Firebird] --> E10[E10 SQL Anywhere] --> E11[E11 PostgreSQL] --> E12[E12 MySQL] --> E13[E13 MariaDB] --> E14[E14 SQL Server 2012+] --> E15[E15 SQL Server 2008]
  E16[E16 Oracle placeholder]
```

**First epic: E01 Console shell and BFF.** It is the first UI-first slice: every later slice renders inside its shell and reaches the gateway through its BFF route. The user's least-sure epic is still open (OQ-3).

### E01: Console shell and BFF (R1)

[Epic](../initiative-data-gateway/tickets/epic-gw-r1-console-shell/epic-gw-r1-console-shell.md). Owns CAP-1. Operators open the console through the BFF and see that the gateway is up. Done when the console loads through the BFF and shows health. Moves OKR-1. Needs nothing.

Saved for this epic:
- Gateway skeleton with `/healthz`, `/readyz` and the system health API.
- BFF proxies `/proxy/rdbms/**`; unknown routes → `route-not-found`.
- Console shell with navigation, system-mode bar on every page and a health page.

### E02: System store (R2)

[Epic](../initiative-data-gateway/tickets/epic-gw-r2-system-store/epic-gw-r2-system-store.md). Owns CAP-2, CAP-3, CAP-4, CAP-5 (list kernel). Operators run the gateway on a configured system store. Done when an empty data dir starts with `provider=sqlite, source=default` and the wizard switch applies on restart. Moves OKR-1, OKR-2, OKR-3. Needs E01.

Saved for this epic:
- Switch the store via env or setup wizard: test the candidate, migrate it, write `system.env`, keep `system.env.prev`; restart only, no hot swap, no automatic fallback, no data copy.
- Startup order: load key ring → open store → migrate → create canary if missing → verify canary.
- On key mismatch the gateway still starts; undecryptable connections get `CredentialsReadable=false` (`credentials-unreadable`).
- System mode `sandbox` by default; 428 without `If-Match`, 412 when stale.
- Settings from the settings key catalog; `defaults.maxPageSize` above 1,000 rejected; `PUT /system/settings/system.mode` → 404 `setting-not-found`.
- Release-1 verified store providers: SQLite, PostgreSQL, SQL Server.

### E03: Core pipeline (Decision P1)

[Epic](../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md). Owns CAP-9, with CAP-10 and CAP-11 contracts. Every GraphQL and OData request runs through one dialect-neutral pipeline. Done when the end-to-end harness passes on a fake dialect pack. Moves OKR-2. Needs E01 (the gateway solution and test projects of E01 story 1). Contracts first (user directive under P1): its contracts and registry story blocks E04 and every pack's Connect story.

Saved for this epic:
- Pipeline: GraphQL/OData → `QueryIR` → `QueryValidator` → base `SqlGenerator` → `CommandExecutor`; per-dialect code limited to a dialect pack.
- DAB-style operators `eq neq gt gte lt lte contains notContains startsWith endsWith isNull in`, `and`/`or`.
- HMAC-signed keyset cursors in each dialect's best seek form.
- Upsert contract by primary key; views and no-PK tables → `upsert-not-supported`.

### E04: Connections (R3)

[Epic](../initiative-data-gateway/tickets/epic-gw-r3-connections/epic-gw-r3-connections.md). Owns CAP-6, CAP-3 (recovery), CAP-5. Developers manage Firebird connections in the console. Done when a developer tests, saves, searches and recovers a Firebird connection in the console. Moves OKR-3. Needs E03 contracts story.

Saved for this epic:
- `/api/v1/connect` only tests: version and capabilities, or a categorized failure (network/DNS, timeout, auth, TLS, database not found, unsupported server, driver error) with a safe message.
- Connect button runs test → save → analyze as a stepper: per-step state, elapsed time, stop at the failed step, retry of that step only.
- Create, read, replace, retest and delete encrypted connections; every read redacted.
- Environment `sandbox` / `production`, default `production`.
- Policy within hard limits: page ≤ 1,000, timeout ≤ 30 s, writes and count opt-in. No per-connection write caps (Decision P5).
- PUT with a new connection string clears `credentials-unreadable`.

### E05: Schema and monitoring (R4)

[Epic](../initiative-data-gateway/tickets/epic-gw-r4-schema-and-monitoring/epic-gw-r4-schema-and-monitoring.md). Owns CAP-7 (orchestration, annotations, SDL/CSDL), CAP-8, CAP-6 (health monitor). Developers see the analyzed schema and live connection health. Done when analyze, annotate and the Background jobs page work on a fake schema reader. Moves no OKR directly. Needs E04.

Saved for this epic:
- Analyze runs: own id and status, at most one active run per connection (409 `analyze-already-running` with `runId`), global executor cap; unchanged schema creates no version.
- Annotations: note, enum, hidden; author and history; revert; `If-Match` on PATCH.
- Quartz.NET `RAMJobStore` only; schedule edits apply without restart; runs recorded; retention cleanup.
- Health check with stagger, jitter, concurrency cap, timeout and backoff; stale display `check-stale`.
- Drift check marks `SchemaCurrent=false`, recommends Refresh and never starts an analyze; stalled and stuck runs reaped.
- No catalog SQL and no native type names (Decision O3 addendum).

### E06: Query (R5)

[Epic](../initiative-data-gateway/tickets/epic-gw-r5-query/epic-gw-r5-query.md). Owns CAP-10. Integrators query tables through GraphQL and OData. Done when a Firebird table pages through `/graphql` and `/odata` in the playground with matching pages. Moves OKR-2. Needs E03 and E05.

Saved for this epic:
- Tables without PK page through a unique NOT NULL index; views page only with caller-declared unique cursor columns, else one page and `after` → 400.
- OData `$filter`, `$orderby`, `$select`, `$top` (total cap), `$skiptoken`; page size via `Prefer: odata.maxpagesize` or `X-Page-Size`.
- Playground "Dry run" toggle, off by default and never turned on by the console; the run bar shows the connection name and environment badge as display only, with no warning or dialog.
- Risk: OR-expanded seek may lose index use; redundant leading bound; verify plans.

### E07: Mutations (R6)

[Epic](../initiative-data-gateway/tickets/epic-gw-r6-mutations/epic-gw-r6-mutations.md). Owns CAP-11. Integrators write and upsert rows through guarded GraphQL and OData mutations. Done when create, update, delete and upsert run on Firebird from the playground, with no confirmation step. Moves no OKR directly. Needs E03 and E06.

Saved for this epic:
- GraphQL `createX`, `updateX(filter, item)`, `deleteX(filter)`, `upsertX(item)`.
- OData key-addressed POST, PATCH, DELETE and `PUT /odata/{entitySet}({key})`; 0 rows → 404.

### E08: MCP and remaining (R7)

[Epic](../initiative-data-gateway/tickets/epic-gw-r7-mcp-and-remaining/epic-gw-r7-mcp-and-remaining.md). Owns CAP-12, CAP-2 (flagged providers), CAP-5. Agents use the gateway through MCP. Done when an agent learns, dry-runs and executes under the system-mode rule. Moves OKR-3. Needs E07.

Saved for this epic:
- MCP learn, `rdbms_validate_query` (same use case as `X-Dry-Run`) and annotate tools on any connection.
- Issue, list and revoke MCP API keys (revoked key → 401); console install recipes.
- Verify the MySQL, MariaDB and Firebird store providers one at a time before removing the experimental flag; there is no Oracle store provider while Oracle is ignored.
- Real-DB claims list (story 6), non-blocking.

### E09: Firebird dialect pack

[Epic](../initiative-data-gateway/tickets/epic-gw-dialect-firebird/epic-gw-dialect-firebird.md). Owns CAP-13 (Firebird), with CAP-7, CAP-10, CAP-11 dialect parts. The reference dialect of every slice. Done when Connect, Analyze, Read SQL and Write SQL pass golden SQL with mocked drivers. Moves OKR-2. Needs E03.

Saved for this epic:
- Firebird 5.0 first; 3.0 minimum; SQL dialect 3 databases only.
- Upsert `UPDATE OR INSERT … MATCHING`.

### E10: SAP SQL Anywhere dialect pack

[Epic](../initiative-data-gateway/tickets/epic-gw-dialect-sql-anywhere/epic-gw-dialect-sql-anywhere.md). Owns CAP-13 (SQL Anywhere). Done when the four pack stories pass golden SQL and the missing-client test. Moves OKR-2. Needs E03, E09.

Saved for this epic:
- SAP .NET provider from the client install (`RDBMS_SQLANYWHERE_CLIENT_DIR`, ODBC fallback, 422 `driver-not-installed` when absent); risk: the provider is not on NuGet.
- `SELECT PROPERTY('ProductVersion')`, `SELECT TOP n` with OR-expanded seek, `"x"` quoting, `INSERT … ON EXISTING UPDATE` upsert.

### E11: PostgreSQL dialect pack

[Epic](../initiative-data-gateway/tickets/epic-gw-dialect-postgresql/epic-gw-dialect-postgresql.md). Owns CAP-13 (PostgreSQL). Done when the four pack stories pass golden SQL on PostgreSQL 19. Moves OKR-2. Needs E03, E10.

Saved for this epic:
- PostgreSQL 19 first acceptance target; 18 and 12 supported; 12 minimum (Decision P3).
- Upsert `ON CONFLICT`.

### E12: MySQL dialect pack

[Epic](../initiative-data-gateway/tickets/epic-gw-dialect-mysql/epic-gw-dialect-mysql.md). Owns CAP-13 (MySQL). Done when the four pack stories pass golden SQL. Moves OKR-2. Needs E03, E11.

Saved for this epic:
- 8.0.19 minimum; upsert `ON DUPLICATE KEY UPDATE`; another unique key → `upsert-ambiguous-key`.

### E13: MariaDB dialect pack

[Epic](../initiative-data-gateway/tickets/epic-gw-dialect-mariadb/epic-gw-dialect-mariadb.md). Owns CAP-13 (MariaDB). Done when the four pack stories pass golden SQL and the detection unit tests with a mocked `VERSION()`. Moves OKR-2. Needs E03, E12.

Saved for this epic:
- MariaDB 10.5+ separate from MySQL: `server-dialect-mismatch` across the two families.
- `INSERT/DELETE … RETURNING`, sequences, JSON as a LONGTEXT alias, OR-expanded seek, backtick quoting, `ON DUPLICATE KEY UPDATE` upsert; another unique key → `upsert-ambiguous-key`.

### E14: SQL Server 2012+ dialect pack

[Epic](../initiative-data-gateway/tickets/epic-gw-dialect-sql-server/epic-gw-dialect-sql-server.md). Owns CAP-13 (SQL Server 2012+). Done when the four pack stories pass golden SQL. Moves OKR-2. Needs E03, E13.

Saved for this epic:
- Upsert `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` then `INSERT … SELECT … WHERE NOT EXISTS`, never `MERGE`.
- A supplied identity key uses `SET IDENTITY_INSERT`; a refusal → `identity-override-denied`.

### E15: SQL Server 2008 / 2008 R2 dialect pack

[Epic](../initiative-data-gateway/tickets/epic-gw-dialect-sql-server-2008/epic-gw-dialect-sql-server-2008.md). Owns CAP-13 (SQL Server 2008). Last scheduled dialect; no real environment exists. Done when golden SQL passes with the 2008 disallow list. Moves OKR-2. Needs E14.

Saved for this epic:
- Major 10 with `serverGeneration=2008`: no `OFFSET/FETCH`, `IIF`, `CONCAT`, `TRY_CONVERT`, `FORMAT` in generated SQL; `TOP (n)` seek.
- The 2012+ upsert form, no `MERGE`; `serverNotice=end-of-support` shown, never blocking; TLS 1.2 hint on handshake failure.

### E16: Oracle dialect pack (placeholder)

[Epic](../initiative-data-gateway/tickets/epic-gw-dialect-oracle/epic-gw-dialect-oracle.md). Ignored for now (Decision O1): kept as a placeholder, not refined and not scheduled. Owns nothing until the user brings Oracle back (OQ-5).

## Deferred decisions and risks

| ID | Decision or question | Owner | Needed when |
|---|---|---|---|
| **OQ-1 — Write caps** | Per-connection write caps and any write ceiling, deferred by Decision P5 | User | A connection needs a write limit other than 1,000 rows |
| **OQ-2 — First-release cut** | Which epics could wait for a later release? Candidates: E15 (no real environment exists), E08's flagged store-provider verification, and the later dialect packs E12–E14 | User | Before E03 starts |
| **OQ-3 — Least-sure epic** | Which epic is the user least sure of? | User | At E01 inception |
| **OQ-4 — Other Linux engines** | Slot 7 of Decision O1 is empty; which engine, if any, joins the list? | User | When an engine is proposed |
| **OQ-5 — Oracle** | When does Oracle come back from the placeholder E16? | User | When the user brings Oracle back |
| **OQ-6 — Epic links after the move** | Closed 2026-12-14: the epics moved under `initiative-data-gateway/tickets/` and the links in this PRD point to the new paths | Product owner | Done |
| **OQ-7 — OKR counter-checks** | Confirm or replace the three counter-checks under OKRs | User | Before E01 inception |

**Risks to the whole**

| Risk | What is being done | Status |
|---|---|---|
| No IAM: anyone on the network can use the API or flip the system mode | Private install for authorized people; MCP API key; ingress exposes only `/mcp` (INV-23); IAM in a later plan | ⚠️ accepted 2026-12-11 |
| System mode left on `production` lets agents execute on production connections | System-mode bar on every page; marking a connection or the system `production` is the authorization, with no confirmation step (Decision Y1, 2026-12-14) | ⚠️ operator duty |
| Background checks add load to customer production databases | Bounds in INV-21 | ⚠️ accepted 2026-12-12 |
| Real-database claims wait for DevOps environments; SQL Server 2008 has none | Non-blocking [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md); spec-first tests (INV-26) | ⚠️ open claims |
| Key ring loss or a machine change makes stored secrets unreadable | Gateway still starts and flags `credentials-unreadable`; back up store and keys together | ⚠️ accepted 2026-12-12 |

Single-epic risks are saved under their epics. The full list is in the spine [Risks](../arch-data-gateway/arch-data-gateway.md#risks).

## Assumptions

- The three OKR counter-checks are drawn from existing requirements and have not been reviewed by the user as counter-checks (OQ-7).
