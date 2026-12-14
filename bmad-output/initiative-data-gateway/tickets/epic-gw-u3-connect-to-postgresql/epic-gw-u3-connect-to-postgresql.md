---
type: epic
title: "Developers test, save, find, manage and recover PostgreSQL connections in the console"
parent: initiative-data-gateway
covers: ["E03", "CAP-6", "CAP-3", "CAP-5", "CAP-9", "CAP-13"]
okrs: []
invariants: ["INV-2", "INV-5", "INV-7", "INV-17", "INV-18", "INV-19", "INV-20", "INV-24"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md
after: []
refined: true
risk: high
---

# Developers test, save, find, manage and recover PostgreSQL connections in the console

## Description

Developers connect a PostgreSQL database through the console Connect stepper, see it listed, find it by search and filter, open its detail with the conditions and the read-only policy, retest, edit and delete it, change its policy through the API, and re-enter credentials after a key mismatch. The slice also builds the first core pipeline parts that these journeys use: the neutral contracts, the dialect pack interfaces, the dialect registry and the target connection open with its failure classification. PostgreSQL is the reference dialect (Decision Z3). Slice U3 of the [data gateway plan](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices); E03 of the [PRD epic map](../../../prd-data-gateway/prd-data-gateway.md#e03-connect-to-postgresql-u3).

## Outcome

A developer picks PostgreSQL in the Connections page **Connect** sheet and sees step 1 end ✅ with the version and capabilities or ❌ with one categorized reason. After **Save**, the connection appears as ⚪ `Not tested` and turns ✅ `Connected` after **Retest**. The developer finds it with search, filters and **Load more**, sees its conditions and read-only policy, edits and deletes it. After a key mismatch, the developer re-enters only the connections flagged 🔑 `Credentials unreadable`.

## OKRs

This epic moves no release-1 key result directly (PRD [E03](../../../prd-data-gateway/prd-data-gateway.md#e03-connect-to-postgresql-u3) and [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs), Decision Z5).

| ID | Key result | Today | Verified by | Read when | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| — | None in this epic | — | — | — | — |

## Invariants

- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-5 — Page size:** IF a request asks for more than 1,000 rows per page or more than the connection's `maxPageSize`, THEN the gateway shall reject the request with `page-size-exceeded`.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-17 — Advisory health:** The gateway shall not use connection health to allow or refuse an operation.
- **INV-18 — One operation per endpoint:** Each control-plane endpoint shall perform one operation without server-side chaining.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-20 — One error registry:** The gateway shall take every error code from the single error-code registry.
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.

## Requirements

PRD trace: E03; CAP-6, CAP-3 (recovery), CAP-5 (connection list), CAP-9 (contracts, dialect pack registry, open and classification), CAP-13 (PostgreSQL Connect); INV-2, INV-5, INV-7, INV-17, INV-18, INV-19, INV-20, INV-24 ([PRD](../../../prd-data-gateway/prd-data-gateway.md#e03-connect-to-postgresql-u3), [id map](../../../prd-data-gateway/requirement-id-map.md): former FR-04, FR-07–FR-11, FR-15, FR-23, FR-24, FR-27, NFR-02, NFR-03, NFR-13).

- **E03-REQ-01 — Query model:** The core shall define one QueryIR that both translators produce and the base generator consumes.
- **E03-REQ-01 — Contracts:** The core shall define the neutral service contracts and the dialect pack contract of [13a](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md).
- **E03-REQ-01 — Registry:** WHEN a connection's dialect has a registered pack with the needed part, the registry shall return that pack.
- **E03-REQ-01 — No pack:** IF no pack is registered for the dialect, THEN the registry shall return `dialect-not-supported`.
- **E03-REQ-01 — Release-1 dialects:** The registry shall resolve only `postgresql` and `firebird` in release 1 (Decision Z3).
- **E03-REQ-01 — Missing part:** IF the registered pack lacks the read or write part, THEN the registry shall return that part's not-available code.
- **E03-REQ-01 — Write limit value:** The core shall define one fixed write limit of 1,000 rows for every database write.
- **E03-REQ-02 — Open:** WHEN a command starts, the executor shall open the target connection under the 10 s connect timer and the request budget.
- **E03-REQ-02 — Open failure:** IF the open fails, THEN the executor shall return one `connect-*` registry code without values or driver text.
- **E03-REQ-02 — Test doubles:** The test-support library shall provide scripted ADO.NET doubles that run connect and executor tests with no database.
- **E03-REQ-03 — Test a connection string:** WHEN a caller posts a string for a registered dialect to `/api/v1/connect`, the gateway shall return only the server version and capabilities.
- **E03-REQ-03 — Categorized connect failure:** IF the open or the version detection fails, THEN the gateway shall return 422 with exactly one categorized code and a safe message.
- **E03-REQ-04 — Connect test step:** WHEN the developer presses **Connect**, the console shall run the connect call as stepper step 1 with its state and elapsed time.
- **E03-REQ-05 — Dialect picker:** The Connect sheet shall list PostgreSQL and Firebird in Decision Z3 order and block a dialect whose pack has not shipped.
- **E03-REQ-06 — Connect PostgreSQL:** WHEN a developer tests a PostgreSQL connection string, the dialect pack shall return the server version and capabilities or a categorized connect error.
- **E03-REQ-07 — Save encrypted:** WHEN a connection is created, the gateway shall open the target once to detect the server and complete the connection string (Decision Y9).
- **E03-REQ-07 — Store encrypted:** WHEN detection succeeds, the gateway shall store the completed string encrypted under a per-connection data key.
- **E03-REQ-07 — Not tested after save:** WHEN a connection is created, the gateway shall write its `Reachable` condition as `unknown` with reason `never-tested`.
- **E03-REQ-07 — No environment field:** The create request, the connection DTO and the `R3_Connections` migration shall carry no `environment` field (Decision Z2).
- **E03-REQ-08 — Save step:** WHEN the test step is done, the console shall run the save call as step 2 and retry only that step on failure.
- **E03-REQ-09 — Connections list:** The console shall list saved connections with their status badge, showing ⚪ `Not tested` until a retest.
- **E03-REQ-10 — Search text:** WHEN a connection is created, replaced or deleted, the gateway shall update its search text in the same transaction.
- **E03-REQ-11 — Manage:** The gateway shall get, replace with `If-Match`, retest and delete a saved connection.
- **E03-REQ-11 — Missing or stale If-Match:** IF a replace has no `If-Match` or a stale one, THEN the gateway shall return 428 `if-match-required` or 412 `precondition-failed`.
- **E03-REQ-11 — Retest result:** WHEN a retest finishes, the gateway shall write the `Reachable` condition with the result.
- **E03-REQ-11 — Invalidate on change:** WHEN a connection is replaced or deleted, the gateway shall clear its driver pool and read-cache entry before it answers.
- **E03-REQ-12 — Detail and row actions:** The console shall let the developer view, edit, retest and delete a connection, never disabling an action for health.
- **E03-REQ-12 — Detail content:** WHEN the developer opens a connection, the console shall show its conditions and its policy read-only.
- **E03-REQ-13 — Policy:** The gateway shall store a policy of `maxPageSize` 1–1,000, `timeoutSeconds` 1–30, `allowWrites` and `allowCount`.
- **E03-REQ-13 — Policy out of range:** IF a policy field is out of range, THEN the gateway shall return 400 `validation-failed` naming the field.
- **E03-REQ-13 — Policy view:** The connection detail shall show the policy read-only and offer no policy form (Decision Y8).
- **E03-REQ-14 — Find connections:** The gateway shall list connections with `q`, the advanced filter, `orderBy` and cursor pages per the list contract.
- **E03-REQ-14 — Invalid list request:** IF the filter, the cursor or the page size is invalid, THEN the gateway shall return 400 with the list-contract code.
- **E03-REQ-15 — Find in the console:** The Connections page shall offer the search box, the advanced filter builder, filter chips and **Load more**.
- **E03-REQ-16 — Recover unreadable credentials:** WHEN the user re-enters the string of a `credentials-unreadable` connection, the gateway shall store it under a new data key and clear the flag.
- **E03-REQ-16 — Isolate a flagged connection:** IF a call needs the secret of a flagged connection, THEN the gateway shall return 409 `credentials-unreadable` for that call only.

PRD trace per requirement: E03-REQ-01, E03-REQ-02 → CAP-9, INV-2, INV-7, INV-19, INV-20; E03-REQ-03 to E03-REQ-06 → CAP-6, CAP-13, INV-7, INV-18, INV-19, INV-24; E03-REQ-07 to E03-REQ-13 → CAP-6, INV-5, INV-7, INV-17, INV-18, INV-19, INV-24; E03-REQ-14, E03-REQ-15 → CAP-5, INV-5, INV-24; E03-REQ-16 → CAP-3, INV-19, INV-24.

## Story Coverage Matrix

Build order: 19.1, 19.2, 19.3, 19.4, 19.5, 19.6, 19.7, 19.8, 19.9. Stories 19.1, 19.2 and 19.3 are accepted in the console through story 19.4 (Decision Z4).

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **19.1** [Define the neutral pipeline contracts, QueryIR and the dialect registry](tickets/story-define-neutral-contracts-and-registry.md) | QueryIR, pack contract, registry (`postgresql`, `firebird`), `ErrorCodes`, `Limits.MaxWriteRows`; accepted through 19.4 | E03-REQ-01 | INV-2, INV-19, INV-20 | none |
| **19.2** [Open target connections and classify open failures](tickets/story-open-target-connections-and-classify-open-failures.md) | Executor open step, open classification, scripted ADO.NET doubles; accepted through 19.4 | E03-REQ-02 | INV-7, INV-19 | none |
| **19.3** [Developers test a connection string from the Connect sheet](tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md) | Neutral connect endpoint + Connect sheet, dialect picker, stepper step 1; accepted through 19.4 | E03-REQ-03, E03-REQ-04, E03-REQ-05 | INV-7, INV-18, INV-19, INV-24 | none |
| **19.4** [Developers test a PostgreSQL connection string from the Connect sheet](tickets/story-developers-test-a-postgresql-connection-string-from-the-connect-sheet.md) | PostgreSQL pack Connect part (allowlist, forced settings, version, capabilities, error map) + PostgreSQL entry of the Connect sheet; visible acceptance of 19.1–19.3 | E03-REQ-06 | INV-7, INV-18, INV-19, INV-24 | none |
| **19.5** [Developers save a tested connection from the stepper and see it listed](tickets/story-developers-save-a-tested-connection-from-the-stepper-and-see-it-listed.md) | Encrypted create of the completed string, `never-tested` conditions, first list page + stepper step 2, Connections list | E03-REQ-07, E03-REQ-08, E03-REQ-09, E03-REQ-10 | INV-18, INV-19, INV-24 | none |
| **19.6** [Developers view, edit, retest and delete a connection](tickets/story-developers-view-edit-retest-and-delete-a-connection.md) | Get, replace with `If-Match`, retest, delete, pool and cache invalidation + detail sheet with conditions and read-only policy, row actions | E03-REQ-11, E03-REQ-12, E03-REQ-10 | INV-17, INV-19, INV-24 | none |
| **19.7** [Developers see a connection's policy and change it through the API](tickets/story-developers-see-a-connections-policy-and-change-it-through-the-api.md) | Policy `PATCH`, defaults, bounds, cache invalidation + read-only policy view | E03-REQ-13 | INV-5, INV-7, INV-17, INV-24 | none |
| **19.8** [Developers find connections by search, filter and cursor pages](tickets/story-developers-find-connections-by-search-filter-and-cursor-pages.md) | `q`, filter tree (`dialect`, `tags`, `health`, condition reason, `serverVersion`, dates), cursor pages + search box, filter builder, chips, **Load more** | E03-REQ-14, E03-REQ-15 | INV-5, INV-24 | none |
| **19.9** [Developers recover connections after a key mismatch](tickets/story-developers-recover-connections-after-a-key-mismatch.md) | `credentials-unreadable` flag, isolation, re-entry, canary reset + 🔑 badge and re-entry action | E03-REQ-16 | INV-19, INV-24 | none |

## Done when

- Every story's Verify line passes in CI with the default test command, which runs without any database (INV-26).
- On PostgreSQL with the mocked Npgsql driver, a developer tests, saves, searches, filters, retests, edits, deletes and recovers a connection in the console, and sees its conditions and read-only policy on the connection detail.
- The console checks of story 19.4 pass, which closes stories 19.1, 19.2 and 19.3: step 1 shows ✅ `Done` with version 19.0 and the capabilities, a wrong password shows ❌ `connect-auth-failed` with **Retry test** and nothing is saved.
- The dialect picker lists PostgreSQL and Firebird (`Arrives in U9`) and no roadmap dialect; the registry answers `dialect-not-supported` for `sqlanywhere`, `mysql`, `mariadb`, `sqlserver` and `oracle`.
- No U3 API, migration or screen carries a connection environment, an MCP badge or a system-mode element (Decision Z2).
- Limits hold: connect ≤ 10 s, `timeoutSeconds` ≤ 30, `maxPageSize` and `first` ≤ 1,000 (INV-5, INV-7).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the story 17.1 architecture test.

## Boundaries

- Non-goal: the analyze step of the stepper and the schema explorer (U4, story 20.1); the background health check and the full Connections monitor (U8, story 24.3).
- Non-goal: Firebird Connect (U9, story 25.1); the roadmap dialect packs SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+ and SQL Server 2008 / 2008 R2, and Oracle while it is set aside (Decision Z3, [Product Roadmap](../../../../docs/ProductRoadmap.md#further-dialect-adapters)).
- Non-goal: the connection environment (field, `PATCH …/environment`, radio, tag, MCP badge, filter field), the system mode and MCP agent access (Decision Z2, [Product Roadmap](../../../../docs/ProductRoadmap.md#mcp-agent-access)).
- Non-goal: executor read and write execution (stories 22.1 and 23.2); per-connection write caps and any write ceiling (deferred by Decision P5, PRD OQ-1); a console policy form (deferred by Decision Y8; the policy is changed through the API).
- Non-goal: Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests and connections (deferred to a later plan, decision 2026-12-12).
- Touch point: gateway solution, test projects and architecture test — the core projects join them; owner: story 17.1.
- Touch point: console shell and navigation — the Connections page replaces its "Arrives in U3 — Connections" placeholder; owner: story 17.2.
- Touch point: key ring and canary — consumed to wrap data keys and flag unreadable connections; owner: story 18.2.
- Touch point: list kernel and read-through cache — consumed for the Connections list and invalidated on replace, delete and policy changes; owner: story 18.4.
- Touch point: executor open step and scripted ADO.NET doubles — reused by read execution (story 22.1) and write execution (story 23.2); owner: story 19.2.
- Touch point: Connect stepper — U4 adds step 3 Analyze (story 20.1); U9 enables Firebird in the dialect picker (story 25.1).
- Touch point: Real-DB claims list — PostgreSQL connect claim R7-PG-1 and store claim R7-PGS-4, opt-in and non-blocking; owner: story 25.6.

## References

- parent — [initiative-data-gateway](../../initiative-data-gateway.md), sections Capabilities, Invariants, Notes
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#e03-connect-to-postgresql-u3), section E03: Connect to PostgreSQL (U3)
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), Delivery slices (U3), [Decisions log](../../../arch-data-gateway/arch-data-gateway.md#decisions-log) (Z2–Z5), [Testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)
- design — [01-connections.md](../../../arch-data-gateway/detail-design/01-connections.md)
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections), sections Connections, Connection monitor, Connect flow
- design — [11-system-entity-list-contract.md](../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md)
- design — [10-minimal-api-catalog.md](../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md)
- design — [00-system-store-and-bootstrap.md](../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l)
- design — [13-core-pipeline-and-dialect-packs.md](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md), [13a core pipeline contracts](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md)
- design — [PostgreSQL dialect](../../../arch-data-gateway/detail-design/dialects/postgresql.md#connect--parse-forced-settings-and-detection), sections Connect and Errors

## Notes

- Decision: 2026-12-14 (Decisions Z2–Z5, user; spine r15 Delivery slices). New slice U3 = PRD E03 = initiative epic 19. It absorbed old E03 story 1 (contracts and registry → 19.1), old E03 story 7 part (a) (open, classification and scripted ADO.NET doubles → 19.2; read execution → 22.1, write execution → 23.2), old E04 story 1 (test → 19.3), old E11 story 6 (Connect to PostgreSQL → 19.4, retitled as the visible acceptance story), old E04 story 2 (save → 19.5), old E04 story 5 (view, edit, retest, delete → 19.6), old E04 story 3 policy part only (→ 19.7; its environment part is roadmap), old E04 story 4 (find → 19.8) and old E04 story 6 (recover → 19.9).
- Decision: 2026-12-14 (Decision Z2). The connection environment and every MCP element leave this slice: the environment endpoint, default, radio, tag, MCP badge, filter field and its read-cache rule for the system mode (old E04 requirements 4, 13 and 14) are roadmap. `POST /api/v1/connections`, the DTO and the `R3_Connections` migration have no `environment` field (story 19.5).
- Decision: 2026-12-14 (Decision Z3). PostgreSQL is the reference dialect and the first release-1 pack; Firebird follows in U9. The registry resolves only `postgresql` and `firebird`; the picker shows Firebird as `Arrives in U9` and lists no roadmap dialect. This supersedes Decisions O1 and P1's "Firebird is the reference dialect" for this slice, and story 19.4 no longer waits on another pack.
- Decision: 2026-12-14 (Decision Z4). Every story ends with a console check on PostgreSQL with the mocked Npgsql driver. Stories 19.1, 19.2 and 19.3 are built in U3, move to review on their unit and API tests, and are done when the console checks of story 19.4 pass. The fake dialect pack stays a unit-test seam, never an acceptance surface.
- Decision: 2026-12-14 (Decision Z5). This slice moves neither release-1 key result directly; the MCP key result and its invariant are roadmap, and no story here cites them.
- Decision: 2026-12-14 (Decision P6, user). Contracts first: the core contracts of story 19.1 are designed first in 13, 13a and 02 and built in this slice, the first one that uses them.
- Decision: 2026-12-12 Decision F (each endpoint does one thing; the console orchestrates) and Decision E (one error-code registry) apply; binding user decisions are in the [spine decisions log](../../../arch-data-gateway/arch-data-gateway.md#decisions-log).
- Decision: 2026-12-14 (Decision N3, re-slice by the product owner). The API-layer stories and the single screen story of old E04 became vertical journeys, each with its gateway endpoint, console surface and rows (stories 19.3, 19.5–19.9).
- Decision: 2026-12-14 (handoff with U2). Story 18.4 owns the INV-22 read-through cache kernel; story 19.6 registers the Connection entry in it, and stories 19.6 and 19.7 invalidate it on replace, delete and policy changes before they answer. Story 18.2 flags undecryptable connections at startup; story 19.9 proves the per-connection flag, isolation, re-entry and canary re-creation.
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). The policy holds only `maxPageSize`, `timeoutSeconds`, `allowWrites` and `allowCount`; every write is limited to 1,000 rows by the core constant `Limits.MaxWriteRows` (story 19.1, [01 write limit](../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5)).
- Decision: 2026-12-14 (Decision Y9, user; [01 API contract](../../../arch-data-gateway/detail-design/01-connections.md#api-contract)). The Save step stores the completed connection string: `POST /api/v1/connections` and a `PUT` with a new string open the target once, run `DetectAsync` and `IConnectionProvider.Complete`, and store the completed string with the detected version; a failed open or detect returns the categorized 422 code and stores nothing. `/connect` only displays the redacted form, and Retest does not re-store the string (stories 19.5 and 19.6).
- Decision: 2026-12-14 (Decision Y8, user). The console policy form is deferred: the policy is changed through `PATCH /api/v1/connections/{id}/policy`, and the connection detail shows it read-only (stories 19.6 and 19.7).
- Decision: 2026-12-14. The C# connect contract and its sequence diagram live in [01 connect endpoint contract](../../../arch-data-gateway/detail-design/01-connections.md#connect-endpoint-contract); the core contracts live in [13a](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md); stories keep requirements and rows only.
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections); no `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from each database's specification; verify with unit, mocked-driver and golden tests. A real-database test is opt-in (`[Trait("Category","RealDb")]`), runs only on a DevOps environment the user designates, and removes everything it created; open claims go to the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never block a story ([spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).
- Decision: 2026-12-14 (PostgreSQL research digest). The [digest](../../../research-data-gateway/digests/dialect-postgresql.md) holds the evidence for the PostgreSQL Connect part (PostgreSQL 12–19 and Npgsql 10.0.4 documentation, accessed 2026-12-14); PostgreSQL 19 is the first acceptance target, 18 and 12 remain supported, and 12 stays the minimum (Decision P3).
- Decision: 2026-12-14 (product owner, Decision Z4 re-cut). Requirement ids renumbered from the old epic-local ids: old core pipeline epic REQ-01 → E03-REQ-01, REQ-07 → E03-REQ-02; old connections epic REQ-01 → E03-REQ-03, REQ-07 → E03-REQ-04, REQ-09 → E03-REQ-05, REQ-02 → E03-REQ-07, REQ-10 → E03-REQ-08, REQ-11 → E03-REQ-09, REQ-16 → E03-REQ-10, REQ-03 → E03-REQ-11, REQ-12 → E03-REQ-12, REQ-05 → E03-REQ-13, REQ-06 → E03-REQ-14, REQ-15 → E03-REQ-15, REQ-08 → E03-REQ-16; old PostgreSQL epic REQ-01 → E03-REQ-06. Old ids not listed are on the product roadmap or belong to another slice.
