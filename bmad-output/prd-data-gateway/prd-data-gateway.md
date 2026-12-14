---
title: "Simple RDBMS data gateway — initiative PRD"
template: prd
label: "Initiative PRD"
version: 1.5.1
revision: "2026-12-14 r16: E06 names OData $count and key-addressed GET (design 04 is the contract); r15 alignment (Decisions Z2–Z5 applied: MCP and further dialect adapters to the Product Roadmap, release 1 = PostgreSQL then Firebird, epics E01–E09 = slices U1–U9, OQ-2, OQ-3, OQ-4 and OQ-7 closed)"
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
  - ../../docs/ProductRoadmap.md
  - ./validation-report-prd-data-gateway.md
---

# Simple RDBMS data gateway — initiative PRD

**Answer first.** The data gateway gives integration developers single-table, parameterized access to customer relational databases through GraphQL and OData, with no raw SQL. Two pass/fail key results grade release 1: zero-config start, and paging with no duplicate or skipped rows. The core pipeline and its dialect extension contract are designed first; then nine epics, E01–E09, deliver the UI-visible slices U1–U9 on two dialects: **PostgreSQL first (the reference dialect), then Firebird**. Every epic ends with something a person can see, click and test in the console. MCP agent access and the other dialect adapters are on the [Product Roadmap](../../docs/ProductRoadmap.md#data-gateway). The first epic is **E01 Console shell and gateway health (U1)**.

## Table of Contents

| Section | Search cues |
|---|---|
| [Problem and users](#problem-and-users) | legacy raw SQL, integration developer, integration app, operator |
| [OKRs](#okrs) | OKR-1 zero-config start, OKR-2 paging; OKR-3 on the roadmap |
| [Scope and non-goals](#scope-and-non-goals) | PostgreSQL, Firebird, supported minimum, Product Roadmap, MCP, out of scope, legacy unchanged |
| [Invariants](#invariants) | INV-1…INV-27, write limit 1,000 rows, identity keys, dry run, Real-DB tests; INV-16 on the roadmap |
| [Shared nouns and seams](#shared-nouns-and-seams) | connection, snapshot, cursor token, dialect pack, BFF |
| [Journeys](#journeys) | UJ-1…UJ-5; UJ-4 on the roadmap |
| [Capabilities Matrix](#capabilities-matrix) | CAP-1…CAP-13, old FR/NFR id map; CAP-12 on the roadmap |
| [Epic map](#epic-map) | E01…E09 = U1…U9, delivery order, first epic |
| [Deferred decisions and risks](#deferred-decisions-and-risks) | OQ-1…OQ-7, whole-initiative risks |
| [Assumptions](#assumptions) | none open |

## Problem and users

**Reader and inputs.** This PRD is for the product owner who slices the epics, the architect and the coding agents that build them. It builds on the [product brief](../product-brief-data-gateway/product-brief-data-gateway.md), the [brainstorm decisions D1–D13](../brainstorm-data-gateway/ideas.md), the [architecture spine](../arch-data-gateway/arch-data-gateway.md) r15 and its [decisions log](../arch-data-gateway/arch-data-gateway.md#decisions-log) (Decisions N, O1–O3, P1–P6, Q1–Q4, Y1–Y18 and Z1–Z5), its [Delivery slices](../arch-data-gateway/arch-data-gateway.md#delivery-slices), and the [Product Roadmap](../../docs/ProductRoadmap.md). The [specification index](../spec-data-gateway/spec-data-gateway.md) routes each capability to its canonical contract.

**Problem.** The legacy Simple RDBMS REST API executes caller SQL after a regex check. Its obsolete controllers point to `/graphql` and `/odata`, but neither endpoint exists. Integration developers need schema knowledge and safe, paged, single-table access to customer databases without sending raw SQL. Today they write SQL by hand against a schema they cannot browse, and a regex check is their only guard.

**What this is.** A new .NET 10 service, `beehexa.rdbms.gateway`, with a Vue console (`rdbms-console`, behind `hexasync.bff`). It ships from the `simple-rdbms-rest-api` repository beside the legacy API, which stays unchanged. The gateway stores connections encrypted on the machine, learns each schema and compiles single-table GraphQL and OData requests into parameterized SQL with cursor pages. The product brief sets it as priority 1 (approved 2026-12-12).

| User | Job |
|---|---|
| Integration developer | Saves connections, analyzes and annotates schemas, and reads and writes tables in the console and through `/graphql` and `/odata` |
| Integration app | Calls `/graphql` and `/odata` with a connection id to read and write rows |
| Operator | Installs the gateway, chooses the system store and edits runtime settings |

Non-users: anyone outside the private install. The gateway runs for authorized people on a trusted network; IAM is in a later plan. AI agents are a roadmap user: they get access through [MCP Agent Access](../../docs/ProductRoadmap.md#mcp-agent-access) (Decision Z2).

## OKRs

**Objective — Safe single-table access from the first start.** Developers and integration apps read and write customer databases through one gateway, with no raw SQL, from the first run.

Each key result is pass/fail and is verified by tests (user decision 2026-12-14). The template's Passable, Good and Excellent bands are not used.

| ID | Key result | Today | Verified by | Read when | Epics |
|---|---|---|---|---|---|
| **OKR-1 — Zero-config start** | The first run with no environment variables creates the SQLite store, runs the migrations and serves the console. | No gateway exists | Start test on an empty data dir: health shows `provider=sqlite, source=default`, every migration is applied, and a Playwright test loads the console through the BFF | E02 acceptance; every release build | E01, E02 |
| **OKR-2 — Paging with no duplicate or skipped rows** | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once. | The legacy API has no cursor paging | Contract tests: 1,003 rows with duplicate sort keys return each id once; OData `@odata.nextLink` pages equal GraphQL pages; golden seek SQL for PostgreSQL and Firebird with mocked drivers. Same-rows checks on real databases go to the [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) | E06 acceptance (PostgreSQL); E09 acceptance (Firebird) | E02, E05, E06, E09 |

Counter-checks (accepted by Decision Z5, 2026-12-14):

- OKR-1 is kept honest by the key ring and canary check on that same first start (CAP-3).
- OKR-2 is kept honest by the page-size limit (INV-5): no test passes by returning one large page.

**On the Product Roadmap (Decisions Z2 and Z5).** OKR-3 — No agent execution on production in sandbox mode — and its counter-check (the MCP learn, validate and annotate tools stay allowed on every connection) moved with [MCP Agent Access](../../docs/ProductRoadmap.md#mcp-agent-access). The id OKR-3 stays reserved for it.

## Scope and non-goals

<a id="out-of-scope-later-plan"></a>

**In now (release 1)**

- Connection management, schema learning and annotations, single-table reads and writes (insert, update, delete, upsert) through GraphQL and OData, background monitoring, the system store, runtime settings and the console.
- DML only, one table per request: no joins, no DDL, no stored procedures, no raw SQL.
- Architecture first (Decision Z3): the core pipeline and the dialect pack extension contract are designed first, contracts-first (Decision P6); each part is built inside the first visible epic that uses it (Decision Z4).
- Exactly two dialects, in this order, latest server version first:

| Plan order | Dialect | Supported minimum | Epics |
|---|---|---|---|
| 1 (reference) | PostgreSQL | 12; 19 is the first acceptance target (Decision P3) | E03 (Connect), E04 (Analyze), E05–E06 (Read SQL), E07 (Write SQL and errors) |
| 2 | Firebird | 3.0 | E09 |

Source of the minimums: [01 Connections, error-code row `server-version-unsupported`](../arch-data-gateway/detail-design/01-connections.md).

**Later, each with what brings it in**

| Item | Trigger |
|---|---|
| MCP agent access: MCP tools, MCP API keys, the install page, the system mode and the connection environment that exist only to gate MCP execution, with OKR-3, INV-16, CAP-12 and UJ-4 (Decisions Z2 and Z5) | The [Product Roadmap item MCP Agent Access](../../docs/ProductRoadmap.md#mcp-agent-access) is scheduled |
| Further dialect adapters in this order: SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+, SQL Server 2008 / 2008 R2, with the `mysql` and `mariadb` store providers (Decision Z3) | The [Product Roadmap item Further Dialect Adapters](../../docs/ProductRoadmap.md#further-dialect-adapters) is scheduled |
| Oracle dialect: set aside (Decision Z3), outside the roadmap adapter order | On the Product Roadmap (Decision Z3) |
| Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests and connections | A later plan |
| Per-connection write caps and any write ceiling (deferred by Decision P5) | On the Product Roadmap (Decision P5) |
| Joins, aggregates, `$expand` | A new requirement |
| Older dialect versions (Firebird 2.x, PostgreSQL below 12; for the roadmap adapters: Oracle 11g, SQL Server 2005 and earlier, SQL Anywhere below 17) | A later plan |
| Passphrase export and import bundle, store-copy job, data migration across machines | A requirement to move data between machines or stores |
| Multi-instance deployment | Load evidence |
| GraphQL introspection endpoint | A customer asks for tool compatibility |
| Total count by default | Performance evidence |

**Out of scope for this initiative**

- SQL Safety: the SQL Safety analyzers and any SQL inspector hook in the gateway (a separate plan for the legacy SQL endpoints, Decision Z1).
- PII and data sensitivity: the `sensitivity` annotation, masking of results and PII ordering rules (Decision P4). The `hidden` annotation stays.
- Database environment setup: the plan holds no task to install, download, start or administer database servers, containers or VMs (Decision O2). DevOps prepares each environment.

**What stays, what changes**

| Part | Status |
|---|---|
| Legacy REST API under `src/SimpleRDBMSRestfulAPI` | Stays unchanged, apart from the existing `[Obsolete]` markers |
| `gateway/` (backend) and `console/` (frontend) | Added |
| Legacy deployment and its callers | Must not change |

**Size.** Nine epics on two dialects. Decisions Z2 and Z3 made the first-release cut (OQ-2 closed): release 1 is E01–E09 (U1–U9) only.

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

**Control**

- **INV-16 — System-mode execution rule:** On the Product Roadmap with MCP (Decisions Z2 and Z5); not a release-1 rule. The id stays reserved for the MCP execution rule in [07 MCP](../arch-data-gateway/detail-design/07-mcp.md).
- **INV-17 — Advisory health:** The gateway shall not use connection health to allow or refuse an operation.
- **INV-18 — One operation per endpoint:** Each control-plane endpoint shall perform one operation without server-side chaining. The console orchestrates test → save → analyze.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-20 — One error registry:** The gateway shall take every error code from the single [error-code registry](../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry). Envelopes: RFC 9457 ProblemDetails on `/api/v1`, `errors[].extensions.code` on GraphQL, the OData error body on OData.

**Operations**

- **INV-21 — Background load bound:** The background jobs shall keep target load within these defaults: health check every 5 min or slower, drift check every 60 min or slower, one cheap query per check, concurrency of 16 or fewer, timeout of 30 s or less, exponential backoff and a per-connection disable. *Check:* a fake clock and a mocked driver over 100 connections assert concurrency ≤ 16, the stagger and the backoff. Real-load claims go to the [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md).
- **INV-22 — Store outage:** IF the system store is unavailable, THEN the data plane shall serve from its in-process read-through cache. A request that needs an uncached entry gets 503 `store-unavailable`.
- **INV-23 — One instance, one port:** The gateway shall run as one instance on one port behind `hexasync.bff`. The ingress shall expose no gateway path in release 1 (Decision Z2); the `/mcp` path returns with MCP on the roadmap.
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.
- **INV-25 — Legacy unchanged:** The data gateway work shall not change or reference the legacy service under `src/SimpleRDBMSRestfulAPI`, apart from the existing `[Obsolete]` markers.

**Testing**

- **INV-26 — Spec-first tests:** The default test command shall run without any database. Each dialect is implemented from its official specification and verified by golden SQL and mocked drivers.
- **INV-27 — Real-database tests (Decision O2):** A real-database test shall run only on a DevOps-provided environment that the user designates. IF a real-database test creates resources, THEN the test owner shall remove every resource before the result counts. The test report names each removed resource and how the removal was confirmed. Real-database tests are opt-in (`[Trait("Category","RealDb")]`) and a missing environment never blocks a story.

## Shared nouns and seams

| Noun | What it is | Major states | Record held by |
|---|---|---|---|
| Connection | A saved target database: dialect, encrypted connection string, tags and policy (page size, timeout, writes and count opt-in) | `untested`, tested; credentials readable or not | System store |
| System store | The gateway's own metadata database, separate from the data plane | SQLite by default; PostgreSQL and SQL Server verified; Firebird flagged experimental | `{dataDir}` and `system.env` |
| Setting | A runtime setting from the settings key catalog | Default or overridden | System store settings |
| Key ring and canary | Machine-bound keys that encrypt secrets, with a startup self-test | `match`, `mismatch` | `{dataDir}/keys`; canary in the system store |
| Analyze run | One analysis of a connection's schema | `pending`, `running`, `succeeded`, `failed` | System store |
| Schema snapshot | Versioned, hashed catalog of a connection; the single source for validation, SDL, CSDL and the console | One version per change | System store |
| Annotation | Note, enum or hidden flag on a table or column, with author and history | Versions | System store |
| Health condition | Advisory conditions `CredentialsReadable`, `Reachable`, `Analyzed`, `SchemaCurrent`, `AnnotationsValid` | `true`, `false`, `unknown` | System store |
| Cursor token | HMAC-signed keyset position for data-plane and system-entity pages | valid, expired, tampered | The caller (stateless) |
| QueryIR | The dialect-neutral model of one single-table request | — | In process (core pipeline) |
| Dialect pack | The only per-dialect code and the extension contract: connect, syntax, schema reader, type mapper, error mapper | release 1 (PostgreSQL, Firebird), roadmap | Gateway code |
| Error code | One code with its HTTP status and message | — | [Error-code registry](../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry) |
| Real-DB claim | A claim that still needs a real database | open, verified | [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) |

The system mode and the connection environment are roadmap nouns: they exist only to gate MCP execution and ship with [MCP Agent Access](../../docs/ProductRoadmap.md#mcp-agent-access) (Decision Z2). A person who wants to label a production connection uses the connection's free `tags`.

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

Analyze runs are moved by E04 (orchestration, with the PostgreSQL schema reader), E08 (stall reaper) and E09 (Firebird schema reader):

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
| Integration apps | `/graphql` and `/odata` with a connection id, on the cluster network | The integrator |
| beehexa.design packages | Console components, tokens and rules | Beehexa design system |
| Legacy REST API | Nothing; its obsolete controllers point to the gateway | Legacy service (unchanged) |

```mermaid
flowchart LR
  Dev[Integration developer] --> BFF[hexasync.bff + console]
  BFF -->|/proxy/rdbms/**| GW[beehexa.rdbms.gateway]
  App[Integration app] -->|/graphql, /odata on the cluster network| GW
  GW --> Store[(System store)]
  GW -->|parameterized SQL| DB[(PostgreSQL and Firebird databases)]
  DevOps[DevOps environments] -.designated real-DB tests.-> GW
  Legacy[Legacy REST API] -.obsolete pointer.-> GW
```

## Journeys

**UJ-1 — Operator starts the gateway.** An operator starts the gateway with no environment variables and gets a running console.

| Step | Capability | Epic |
|---|---|---|
| Start with no environment variables; the SQLite store is created and migrated | CAP-2 | E02 |
| Key ring loads and the canary is verified | CAP-3 | E02 |
| Open the console through the BFF and see health | CAP-1 | E01 |
| Optionally switch the store in the setup wizard; it applies on restart | CAP-2 | E02 |
| Optionally edit runtime settings | CAP-4 | E02 |

**UJ-2 — Developer connects a database and pages a table.** An integration developer connects a PostgreSQL database in the console and pages a table through GraphQL with no duplicate or skipped rows. The same journey runs on Firebird in E09.

| Step | Capability | Epic |
|---|---|---|
| Press Connect: the console runs test → save | CAP-6, CAP-13 | E03 |
| The Connect stepper runs analyze | CAP-6, CAP-7, CAP-13 | E04 |
| Browse the schema explorer and annotate columns | CAP-7 | E04 |
| Build a query in the playground with Dry run on and read the compiled SQL | CAP-10 | E05 |
| Run the query with Dry run off | CAP-10 | E06 |
| Fetch the next page with the cursor | CAP-10 | E06 |

**UJ-3 — Integration app writes rows.** An integration app creates, updates, deletes or upserts rows of one table.

| Step | Capability | Epic |
|---|---|---|
| Send a GraphQL mutation or an OData key-addressed request | CAP-11 | E07 |
| The core pipeline validates limits and identity keys, then compiles the dialect's write SQL | CAP-9, CAP-13 | E07 (PostgreSQL), E09 (Firebird) |
| Receive the written rows or a registry error code | CAP-11 | E07 |

**UJ-5 — Operator watches connection health.** An operator sees each connection's health and one recommended action.

| Step | Capability | Epic |
|---|---|---|
| Background checks keep `Reachable` current | CAP-8 | E08 |
| The drift check marks `SchemaCurrent=false` and recommends Refresh | CAP-8 | E08 |
| The operator re-runs analyze from the console | CAP-7 | E04 |

### Journeys on the Product Roadmap

**UJ-4 — Agent learns and executes under the system-mode rule.** Moved to [MCP Agent Access](../../docs/ProductRoadmap.md#mcp-agent-access) (Decision Z2); no release-1 epic carries it. An AI agent learns a schema, dry-runs a query and executes only where the system mode allows.

```mermaid
flowchart TD
  A[Agent calls MCP learn tools] --> B[Agent dry-runs with rdbms_validate_query]
  B --> C{Execute or mutate tool call}
  C --> D{System mode = production<br/>or connection environment = sandbox?}
  D -->|yes| E[Gateway executes through the core pipeline]
  D -->|no| F[Gateway refuses the call]
```

Capabilities when it returns: CAP-12, the system mode and the connection environment, CAP-9.

## Capabilities Matrix

Each functional and non-functional requirement id of the earlier register, and each epic id of the earlier E01–E16 map, maps to these ids in the [requirement id map](requirement-id-map.md).

| ID | Capability | Owning Epics | OKRs Moved |
|---|---|---|---|
| CAP-1 | **Console shell and health:** gateway skeleton, health API, BFF proxy, console shell with navigation; each later epic adds its pages | E01 | OKR-1 |
| CAP-2 | **System store:** zero-config SQLite start, restart-only store switch, flagged Firebird store provider | E02, E09 | OKR-1 |
| CAP-3 | **Machine-bound secrets:** key ring, canary, key-mismatch flag and credential recovery | E02, E03 | OKR-1 |
| CAP-4 | **Settings:** runtime settings from the settings key catalog (the system mode is roadmap, Decision Z2) | E02 | — |
| CAP-5 | **System-entity lists:** full-text search, advanced filter, order and cursor pages | E02 (kernel, settings), E03 (connections), E04 (analyze runs), E08 (jobs and runs) | OKR-2 |
| CAP-6 | **Connection management:** test, save, manage, policy, health conditions, console Connect stepper (the environment is roadmap, Decision Z2) | E03, E04 (stepper analyze step), E08 (health monitor) | — |
| CAP-7 | **Schema learning:** analyze runs, versioned snapshots, annotations, GraphQL SDL and OData CSDL | E04, E05 (SDL, CSDL), E09 | — |
| CAP-8 | **Background monitoring:** job engine and management, health check, drift check, stall reaper | E08 | — |
| CAP-9 | **Core pipeline:** GraphQL/OData → QueryIR → validator → base SQL generator → executor, dialect-pack registry; designed first, built inside the visible epics | E03 (contracts, registry, open and classification), E05 (validator, translators, read generator, golden harness), E06 (read execution), E07 (write generator and execution) | OKR-2 |
| CAP-10 | **Table reads:** GraphQL and OData reads, keyset cursor pages, dry run, playground | E05 (dry run), E06, E09 | OKR-2 |
| CAP-11 | **Table writes:** create, update, delete and upsert through GraphQL and OData | E07, E09 | — |
| CAP-12 | **Agent access:** MCP tools, MCP keys, install page, system mode and connection environment | None in release 1: [Product Roadmap](../../docs/ProductRoadmap.md#mcp-agent-access) (Decision Z2) | OKR-3 (roadmap) |
| CAP-13 | **Dialect packs:** connect, analyze, read SQL and write SQL per dialect, latest version first, supported minimum per dialect; release 1 = PostgreSQL (reference) and Firebird | E03, E04, E05, E06, E07 (PostgreSQL parts), E09 (Firebird) | OKR-2 |

## Epic map

The nine epics are the UI-visible slices U1–U9 of the spine [Delivery slices](../arch-data-gateway/arch-data-gateway.md#delivery-slices) (Decision Z4, 2026-12-14; supersedes R1–R7, the backend-only core pipeline epic and the per-dialect pack epics). Epic E0n is slice Un. They live under one [initiative-data-gateway](../initiative-data-gateway/initiative-data-gateway.md) container; the product owner re-cuts its tickets from the slice table, and its [board and sprint order](../initiative-data-gateway/sprint-plan.md) come from `tickets.py`. Architecture first: the core pipeline and the dialect pack contract are designed first in [13](../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md), [13a](../arch-data-gateway/detail-design/13-core-pipeline-contracts.md) and [02](../arch-data-gateway/detail-design/02-query-ir-and-dialects.md); each part is built in the first epic that shows it, and the fake dialect pack stays a unit-test seam, never an acceptance surface. Order: E01 → E09; E08 may run beside E05–E07 once E04 is done. The [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) stays a non-blocking cross-epic task, trimmed to PostgreSQL, Firebird and the release-1 store providers.

```mermaid
flowchart LR
  D[Design first: 13, 13a, 02 — core pipeline and dialect pack contract] -.contracts.-> E03
  E01[E01 / U1 Console shell and health] --> E02[E02 / U2 System store, key ring, settings]
  E02 --> E03[E03 / U3 Connect to PostgreSQL]
  E03 --> E04[E04 / U4 Analyze and annotate]
  E04 --> E05[E05 / U5 Preview SQL: dry run]
  E05 --> E06[E06 / U6 Read and page rows]
  E06 --> E07[E07 / U7 Write rows]
  E04 --> E08[E08 / U8 Monitor connections and jobs]
  E07 --> E09[E09 / U9 Firebird end to end]
  R[Roadmap: MCP agent access; SQL Anywhere, MySQL, MariaDB, SQL Server 2012+, SQL Server 2008] -.after release 1.-> E09
```

**First epic: E01 Console shell and gateway health (U1).** Every later epic renders inside its shell and reaches the gateway through its BFF route. The least-sure-epic question is closed: Decision Z4 requires every epic to be visible, clickable and testable (OQ-3).

### E01: Console shell and gateway health (U1)

Owns CAP-1. Operators and developers open the console through the BFF and see whether the gateway is up. Done when the console loads through the BFF and shows ✅ `Gateway reachable` with version and uptime, or ❌ `Gateway unreachable` with **Retry**, and every navigation entry opens its page or names the slice that brings it. Moves OKR-1. Needs nothing.

Saved for this epic:
- Gateway skeleton with `/healthz`, `/readyz` and the system health API.
- BFF proxies `/proxy/rdbms/**`; unknown routes → `route-not-found`.
- Console shell with navigation to Setup, Connections, Schema, Playground, Background jobs and Settings; a page not shipped yet says "Arrives in U<n> — <page>".
- No system-mode bar and no MCP install entry (roadmap, Decision Z2).

### E02: System store, key ring and settings (U2)

Owns CAP-2, CAP-3, CAP-4, CAP-5 (list kernel). Operators run the gateway on a configured system store and edit runtime settings. Done when an empty data dir starts with `provider=sqlite, source=default`, the key ring card shows ✅ `OK` or ⚠️ `Mismatch`, the wizard switch applies on restart, and the Settings page lists, searches, filters and edits settings. Moves OKR-1, OKR-2. Needs E01.

Saved for this epic:
- Switch the store via env or setup wizard: test the candidate, migrate it, write `system.env`, keep `system.env.prev`; restart only, no hot swap, no automatic fallback, no data copy.
- Startup order: load key ring → open store → migrate → create canary if missing → verify canary.
- On key mismatch the gateway still starts; undecryptable connections get `CredentialsReadable=false` (`credentials-unreadable`).
- Settings from the settings key catalog, which holds no `system.mode`; `defaults.maxPageSize` above 1,000 rejected.
- Release-1 verified store providers: SQLite, PostgreSQL, SQL Server; Firebird shown as experimental (verified in E09).

### E03: Connect to PostgreSQL (U3)

Owns CAP-6, CAP-3 (recovery), CAP-5 (connection list), CAP-9 (contracts, dialect pack registry, open and classification), CAP-13 (PostgreSQL Connect). Developers test, save, find, manage and recover PostgreSQL connections in the console. Done when a developer tests, saves, searches, edits, retests, deletes and recovers a PostgreSQL connection in the console. Moves no OKR directly. Needs E02 and the core pipeline design (13, 13a).

Saved for this epic:
- `/api/v1/connect` only tests: version and capabilities, or a categorized failure (network/DNS, timeout, auth, TLS, database not found, unsupported server, driver error) with a safe message.
- Connect runs test → save → analyze as a stepper: per-step state, elapsed time, stop at the failed step, retry of that step only (the analyze step arrives in E04).
- Create, read, replace, retest and delete encrypted connections; every read redacted.
- Policy within hard limits, shown read-only on the connection detail: page ≤ 1,000, timeout ≤ 30 s, writes and count opt-in. No per-connection write caps (Decision P5). No environment field (Decision Z2).
- PUT with a new connection string clears `credentials-unreadable`.
- The dialect registry resolves only `postgresql` and `firebird`; any other dialect → 400 `dialect-not-supported`.

### E04: Analyze and annotate a PostgreSQL schema (U4)

Owns CAP-7 (analyze runs, snapshots, annotations), CAP-6 (Connect stepper analyze step), CAP-5 (analyze runs list), CAP-13 (PostgreSQL Analyze). Developers see the analyzed schema and annotate it. Done when a developer analyzes a PostgreSQL database from the Connect stepper, browses the schema explorer, edits a note, an enum and a hidden flag, reverts one, and refreshes with a diff summary. Moves no OKR directly. Needs E03.

Saved for this epic:
- Analyze runs: own id and status, at most one active run per connection (409 `analyze-already-running` with `runId`), global executor cap; unchanged schema creates no version.
- Annotations: note, enum, hidden; author and history; revert; `If-Match` on PATCH.
- Catalog SQL and native type names stay in the PostgreSQL pack, never in generic code (Decision O3 addendum).

### E05: Preview PostgreSQL SQL in the playground (U5)

Owns CAP-7 (SDL, CSDL), CAP-9 (validator, GraphQL and OData translators, base read generator, golden harness), CAP-10 (dry run, playground), CAP-13 (PostgreSQL Read SQL goldens). Developers see the SQL a GraphQL or OData query compiles to, without touching the database. Done when, with **Dry run** on, **Run** shows the compiled PostgreSQL SQL, the parameter table and warnings, or the validator's error code, and no target database call is made. Moves OKR-2. Needs E04.

Saved for this epic:
- Pipeline: GraphQL/OData → `QueryIR` → `QueryValidator` → base `SqlGenerator` → `CommandExecutor`; per-dialect code limited to a dialect pack.
- DAB-style operators `eq neq gt gte lt lte contains notContains startsWith endsWith isNull in`, `and`/`or`.
- Schema explorer **SDL** and **CSDL** tabs; playground completion from the SDL and `$metadata`.
- Playground "Dry run" toggle, off by default and never turned on by the console; the run bar shows the connection name and dialect only.

### E06: Read and page PostgreSQL rows (U6)

Owns CAP-10, CAP-9 (read execution, cursor codec), CAP-13 (PostgreSQL mocked-driver execution). Integrators and developers query tables through GraphQL and OData and page with cursors. Done when a PostgreSQL table pages through `/graphql` and `/odata` in the playground with matching pages and no duplicate or skipped rows. Moves OKR-2. Needs E05.

Saved for this epic:
- HMAC-signed keyset cursors in each dialect's best seek form (row value on PostgreSQL).
- Tables without PK page through a unique NOT NULL index; views page only with caller-declared unique cursor columns, else one page and `after` → 400.
- OData `$filter`, `$orderby`, `$select`, `$top` (total cap), `$skiptoken`, `$count=true` (first page only, when the connection's count policy allows it, else 400 `count-disabled`) and key-addressed GET `/odata/{entitySet}({key})` (0 rows → 404 `key-not-found`); page size via `Prefer: odata.maxpagesize` or `X-Page-Size`; `X-Cursor-Columns` in the headers panel. Design [04](../arch-data-gateway/detail-design/04-odata.md) is the contract (architect r16, 2026-12-14).

### E07: Write PostgreSQL rows from the playground (U7)

Owns CAP-11, CAP-9 (write and upsert generator, write execution, error mapping), CAP-13 (PostgreSQL Write SQL and errors). Integrators and developers write and upsert rows through guarded GraphQL and OData mutations. Done when create, update, delete and upsert run on PostgreSQL from the playground with no confirmation step, a dry-run write shows the write SQL, and `write-limit-exceeded` shows `limit` and `affected`. Moves no OKR directly. Needs E06.

Saved for this epic:
- GraphQL `createX`, `updateX(filter, item)`, `deleteX(filter)`, `upsertX(item)`.
- OData key-addressed POST, PATCH, DELETE and `PUT /odata/{entitySet}({key})`; 0 rows → 404.
- Upsert contract by primary key; views and no-PK tables → `upsert-not-supported`. PostgreSQL upsert `ON CONFLICT`.

### E08: Monitor connections and background jobs (U8)

Owns CAP-8, CAP-6 (health monitor), CAP-5 (jobs and run lists). Operators see live connection health, schema drift and background job runs. Done when the Background jobs page lists, edits, enables, disables and runs a job now with its history, and the Connections monitor shows the health badge, condition badges and one recommended action. Moves no OKR directly. Needs E04; may run beside E05–E07.

Saved for this epic:
- Quartz.NET `RAMJobStore` only; schedule edits apply without restart; runs recorded; retention cleanup.
- Health check with stagger, jitter, concurrency cap, timeout and backoff; stale display `check-stale`.
- Drift check marks `SchemaCurrent=false`, shows 🧬 `Schema changed` with **Refresh schema**, and never starts an analyze; stalled and stuck runs reaped.

### E09: Firebird end to end (U9)

Owns CAP-13 (Firebird), with the Firebird parts of CAP-7, CAP-10 and CAP-11, and CAP-2 (Firebird flagged store provider). Developers do everything of E03–E07 on a Firebird database. Done when a developer tests, saves, analyzes, previews, reads, pages and writes rows of a Firebird database in the console, and Connect, Analyze, Read SQL and Write SQL pass golden SQL with mocked drivers. Moves OKR-2. Needs E07; each Firebird part follows the PostgreSQL part of the same kind.

Saved for this epic:
- Firebird 5.0 first; 3.0 minimum; SQL dialect 3 databases only.
- Upsert `UPDATE OR INSERT … MATCHING`.
- Risk: OR-expanded seek may lose index use; redundant leading bound; verify plans.
- Verify the Firebird store provider before removing its experimental flag; the setup wizard's Firebird card stays experimental until then.

## Deferred decisions and risks

| ID | Decision or question | Owner | Needed when |
|---|---|---|---|
| **OQ-1 — Write caps** | Closed 2026-12-14: not a question. Per-connection write limits and any write ceiling are on the [Product Roadmap](../../docs/ProductRoadmap.md#per-connection-write-limits) (Decision P5); release 1 keeps the fixed 1,000-row limit | User | Done |
| **OQ-2 — First-release cut** | Closed 2026-12-14 by Decisions Z2 and Z3: release 1 is E01–E09 (U1–U9) only; MCP agent access and the further dialect adapters are on the Product Roadmap | User | Done |
| **OQ-3 — Least-sure epic** | Closed 2026-12-14 by Decision Z4: every epic ends with something a person can see, click and test, and no epic only builds code underneath | User | Done |
| **OQ-4 — Other Linux engines** | Closed 2026-12-14 by Decision Z3: slot 7 is removed from the dialect order | User | Done |
| **OQ-5 — Oracle** | Closed 2026-12-14: not a question. Oracle is set aside on the [Product Roadmap](../../docs/ProductRoadmap.md#further-dialect-adapters), outside the further-dialect-adapter order (Decision Z3); its placeholder stories stay unscheduled | User | Done |
| **OQ-6 — Epic links after the move** | Closed 2026-12-14: the epics moved under `initiative-data-gateway/tickets/` and the links in this PRD point to the new paths | Product owner | Done |
| **OQ-7 — OKR counter-checks** | Closed 2026-12-14 by Decision Z5: the counter-checks are accepted as written; OKR-3's counter-check moved to the roadmap with OKR-3 | User | Done |

**Risks to the whole**

| Risk | What is being done | Status |
|---|---|---|
| No IAM: anyone on the network can use the API | Private install for authorized people; ingress exposes no gateway path in release 1 (INV-23); IAM in a later plan | ⚠️ accepted 2026-12-11 |
| Background checks add load to customer production databases | Bounds in INV-21 | ⚠️ accepted 2026-12-12 |
| Real-database claims wait for DevOps environments | Non-blocking [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md), trimmed to PostgreSQL, Firebird and the release-1 store providers; spec-first tests (INV-26) | ⚠️ open claims |
| Key ring loss or a machine change makes stored secrets unreadable | Gateway still starts and flags `credentials-unreadable`; back up store and keys together | ⚠️ accepted 2026-12-12 |

The former risk "System mode left on `production` lets agents execute on production connections" moved to the roadmap with MCP (Decision Z2). Single-epic risks are saved under their epics. The full list is in the spine [Risks](../arch-data-gateway/arch-data-gateway.md#risks).

## Assumptions

None open. The OKR counter-checks were accepted by Decision Z5 (OQ-7).
