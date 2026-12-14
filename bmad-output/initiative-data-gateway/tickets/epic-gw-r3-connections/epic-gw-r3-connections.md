---
type: epic
title: "Developers manage Firebird connections in the console"
parent: initiative-data-gateway
covers: ["E04", "CAP-6", "CAP-3", "CAP-5"]
okrs: ["OKR-3"]
invariants: ["INV-5", "INV-7", "INV-17", "INV-18", "INV-19", "INV-24"]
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
after: []
status: dropped
refined: true
risk: high
---

# Developers manage Firebird connections in the console

> **Dropped 2026-12-14 (Decision Z4).** Superseded by the release-1 slices U1–U9; see the [initiative](../../initiative-data-gateway.md) and the Notes below. Kept as history.

## Description

Developers connect a database through the console Connect stepper, see it listed, retest, edit and delete it, set its environment and policy, find it by search and filter, and re-enter credentials after a key mismatch. The connect endpoint is dialect-neutral; each dialect pack's Connect story enables its dialect, Firebird first (Decisions O1 and P1). Slice R3 of the [data gateway plan](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices); E04 of the [initiative](../../initiative-data-gateway.md).

## Outcome

A developer connects a database through the Connections page stepper, sees ✅ `Connected` or ❌ `Failed` with the reason after a retest, marks it sandbox, finds it by search and filter, and after a key mismatch re-enters only the connections flagged `credentials-unreadable`.

## OKRs

Pass/fail, verified by tests (PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs)).

| ID | Key result | Today | Verified by | Read when | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-3 | While the system mode is `sandbox`, no MCP tool executes SQL on a connection whose environment is `production`. | The legacy API has no agent guard | Server-side tests for each MCP sample, execute and mutate tool (E08); E04 measures that the environment defaults to `production` and reaches the MCP rule on the next call | E08 acceptance | 3 |

## Invariants

- **INV-5 — Page size:** IF a request asks for more than 1,000 rows per page or more than the connection's `maxPageSize`, THEN the gateway shall reject the request with `page-size-exceeded`.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-17 — Advisory health:** The gateway shall not use connection health to allow or refuse an operation.
- **INV-18 — One operation per endpoint:** Each control-plane endpoint shall perform one operation without server-side chaining.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.

## Requirements

PRD trace: CAP-6, CAP-3 (recovery), CAP-5, OKR-3, INV-5, INV-7, INV-17, INV-18, INV-19, INV-24; INV-16 and INV-22 as inputs owned by E08 and E02 ([PRD](../../../prd-data-gateway/prd-data-gateway.md), [id map](../../../prd-data-gateway/requirement-id-map.md): former FR-04, FR-07–FR-11, FR-24, FR-27, NFR-02, NFR-03, NFR-13).

- **REQ-01 — Test a connection string:** WHEN a caller posts a string for a registered dialect to `/api/v1/connect`, the gateway shall return only the server version and capabilities.
- **REQ-01 — Categorized connect failure:** IF the open or the version detection fails, THEN the gateway shall return 422 with exactly one categorized code and a safe message.
- **REQ-02 — Save encrypted:** WHEN a connection is created, the gateway shall open the target once to detect the server and complete the connection string, and store the completed string encrypted under a per-connection data key (Decision Y9).
- **REQ-02 — Not tested after save:** WHEN a connection is created, the gateway shall write its `Reachable` condition as `unknown` with reason `never-tested`.
- **REQ-03 — Manage:** The gateway shall get, replace with `If-Match`, retest and delete a saved connection.
- **REQ-03 — Missing or stale If-Match:** IF a replace has no `If-Match` or a stale one, THEN the gateway shall return 428 `if-match-required` or 412 `precondition-failed`.
- **REQ-03 — Retest result:** WHEN a retest finishes, the gateway shall write the `Reachable` condition with the result.
- **REQ-03 — Invalidate on change:** WHEN a connection is replaced or deleted, the gateway shall clear its driver pool and read-cache entry before it answers.
- **REQ-04 — Environment:** The gateway shall store a connection's environment as `sandbox` or `production`, defaulting to `production`.
- **REQ-05 — Policy:** The gateway shall store a policy of `maxPageSize` 1–1,000, `timeoutSeconds` 1–30, `allowWrites` and `allowCount`.
- **REQ-05 — Policy out of range:** IF a policy field is out of range, THEN the gateway shall return 400 `validation-failed` naming the field.
- **REQ-06 — Find connections:** The gateway shall list connections with `q`, the advanced filter, `orderBy` and cursor pages per the list contract.
- **REQ-06 — Invalid list request:** IF the filter, the cursor or the page size is invalid, THEN the gateway shall return 400 with the list-contract code.
- **REQ-07 — Connect test step:** WHEN the developer presses **Connect**, the console shall run the connect call as stepper step 1 with its state and elapsed time.
- **REQ-08 — Recover unreadable credentials:** WHEN the user re-enters the string of a `credentials-unreadable` connection, the gateway shall store it under a new data key and clear the flag.
- **REQ-08 — Isolate a flagged connection:** IF a call needs the secret of a flagged connection, THEN the gateway shall return 409 `credentials-unreadable` for that call only.
- **REQ-09 — Dialect picker:** The Connect sheet shall list the scheduled dialects in Decision O1 order and block dialects whose pack has not shipped.
- **REQ-10 — Save step:** WHEN the test step is done, the console shall run the save call as step 2 and retry only that step on failure.
- **REQ-11 — Connections list:** The console shall list saved connections with their status badge, showing ⚪ `Not tested` until a retest.
- **REQ-12 — Detail and row actions:** The console shall let the developer view, edit, retest and delete a connection, never disabling an action for health.
- **REQ-13 — Environment change:** WHEN the developer changes a connection's environment, the console shall send the change at once with no confirmation step and show the new environment tag and MCP badge (Decision Y1).
- **REQ-14 (OKR-3) — Environment reaches the system-mode rule:** WHEN a connection's environment changes, the gateway shall invalidate its read-cache entry before it answers.
- **REQ-15 — Find in the console:** The Connections page shall offer the search box, the advanced filter builder, filter chips and **Load more**.
- **REQ-16 — Search text:** WHEN a connection is created, replaced or deleted, the gateway shall update its search text in the same transaction.

## Story Coverage Matrix

Build order: 1, 2, 5, 3, 4, 6.

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **1** [Developers test a connection string from the Connect sheet](../epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md) | Neutral connect endpoint on the fake pack + Connect sheet, dialect picker, stepper step 1 | REQ-01, REQ-07, REQ-09 | INV-7, INV-18, INV-19, INV-24 | none |
| **2** [Developers save a tested connection from the stepper and see it listed](../epic-gw-u3-connect-to-postgresql/tickets/story-developers-save-a-tested-connection-from-the-stepper-and-see-it-listed.md) | Encrypted create, `never-tested` conditions, first list page + stepper step 2, Connections list | REQ-02, REQ-10, REQ-11, REQ-16 | INV-18, INV-19, INV-24 | none |
| **5** [Developers view, edit, retest and delete a connection](../epic-gw-u3-connect-to-postgresql/tickets/story-developers-view-edit-retest-and-delete-a-connection.md) | Get, replace with `If-Match`, retest, delete, pool and cache invalidation + detail sheet and row actions | REQ-03, REQ-12, REQ-16 | INV-17, INV-19, INV-24 | none |
| **3** [Developers set a connection's environment and policy](../epic-gw-u3-connect-to-postgresql/tickets/story-developers-see-a-connections-policy-and-change-it-through-the-api.md) | Environment and policy PATCH, defaults, cache invalidation + environment radio (no confirmation), MCP badge | REQ-04, REQ-05, REQ-13, REQ-14 | INV-5, INV-7, INV-17, INV-24 | OKR-3 |
| **4** [Developers find connections by search, filter and cursor pages](../epic-gw-u3-connect-to-postgresql/tickets/story-developers-find-connections-by-search-filter-and-cursor-pages.md) | `q`, filter tree, cursor pages + search box, filter builder, chips, Load more | REQ-06, REQ-15 | INV-5, INV-24 | none |
| **6** [Developers recover connections after a key mismatch](../epic-gw-u3-connect-to-postgresql/tickets/story-developers-recover-connections-after-a-key-mismatch.md) | `credentials-unreadable` flag, isolation, re-entry, canary reset + 🔑 badge and re-entry action | REQ-08 | INV-19, INV-24 | none |

## Done when

- Every story's Verify line passes in CI with the default test command, which runs without any database (INV-26).
- On the fake dialect pack, a developer tests, saves, retests, edits, finds, switches to sandbox and recovers a connection in the console.
- After [Connect to Firebird](../epic-gw-u9-firebird-end-to-end/tickets/story-connect-firebird.md) ships, the Connect stepper on Firebird reaches step 2 ✅ and Retest shows ✅ `Connected` with the mocked FirebirdClient (a check, not an `after`).
- OKR-3 input holds: a new connection reads `production`, and an environment change reaches the read cache before the answer (story 3).
- Limits hold: connect ≤ 10 s, `timeoutSeconds` ≤ 30, `maxPageSize` and `first` ≤ 1,000 (INV-5, INV-7).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: dialect specifics (the Connect story of each [dialect pack](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), Decision P1); the background health check, the full health monitor and the analyze step (E05).
- Non-goal: per-connection write caps and any write ceiling (deferred by Decision P5, PRD OQ-1); a console policy form (deferred by Decision Y8; the policy is changed through the API).
- Non-goal: Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests and connections (deferred to a later plan, decision 2026-12-12).
- Touch point: key ring and canary — consumed to wrap data keys and flag unreadable connections; owner: E02 story 2.
- Touch point: list kernel and read-through cache — consumed for the Connections list and invalidated on replace, delete, environment and policy changes; owner: E02 story 4.
- Touch point: dialect pack registry, pack contract, scripted ADO.NET doubles and fake pack — consumed by connect and retest; owner: E03 stories 1, 7 and 8.
- Touch point: console shell and navigation — the Connections page lives in it; owner: E01 story 2.
- Touch point: connection environment — read by the MCP execution rule; owner: E08 story 3.

## References

- parent — [initiative-data-gateway](../../initiative-data-gateway.md), sections Capabilities, Invariants, Notes
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#epic-map), section E04
- design — [01-connections.md](../../../arch-data-gateway/detail-design/01-connections.md)
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections), sections Connections, Connection monitor, Connect flow
- design — [11-system-entity-list-contract.md](../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md)
- design — [10-minimal-api-catalog.md](../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md)
- design — [00-system-store-and-bootstrap.md](../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l)
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md#decisions-log), Decisions log

## Notes

- Decision: 2026-12-12 Decision F (each endpoint does one thing; the console orchestrates) and Decision E (one error-code registry) apply; binding user decisions are in the [spine decisions log](../../../arch-data-gateway/arch-data-gateway.md#decisions-log).
- Decision: 2026-12-14 (Decision N3). Replaces former epic S1 (`epic-gw-s1-connections`); former S1 story 6 (background health check) and the monitor part of story 2 moved to [E05](../epic-gw-r4-schema-and-monitoring/epic-gw-r4-schema-and-monitoring.md).
- Decision: 2026-12-14 (Decisions O1 and P1). Firebird is the reference dialect; the connect endpoint is dialect-neutral and every dialect's builder, allowlist, version query and error map live in its pack's Connect story, Firebird first ([Connect to Firebird](../epic-gw-u9-firebird-end-to-end/tickets/story-connect-firebird.md)).
- Decision: 2026-12-14 (Decision N3, re-slice by the product owner on the lead's entry map). The API-layer stories 1–4 and the single screen story 5 became six vertical journeys, each with its gateway endpoint, console surface and rows; ids are kept and the build order is 1, 2, 5, 3, 4, 6. Former REQ-07 (Connections page) was split into REQ-07 and REQ-09–REQ-13 and REQ-15; the search-index clause of REQ-06 became REQ-16; REQ-14 is the OKR-3 measurement.
- Decision: 2026-12-14 (brief §5). E04 never waits on a dialect pack story: story 1 completes on the fake pack (E03 story 8), the Firebird acceptance is case CF-13 of [Connect to Firebird](../epic-gw-u9-firebird-end-to-end/tickets/story-connect-firebird.md) and a Done-when check here, and retest is verified on the fake pack. This removes the wait cycle between story 1 and Connect to Firebird.
- Decision: 2026-12-14 (entry pins). Story 1 waits on "1.2" (console navigation), "3.1" (registry and pack contract), "3.7" (scripted ADO.NET doubles) and "3.8" (fake dialect pack); story 2 waits on "2.2" (key ring) and "2.4" (list kernel and read-through cache).
- Decision: 2026-12-14 (handoff with E02). E02 story 4 owns the INV-22 read-through cache kernel; this epic registers its Connection entry in that kernel (story 5, the first story that changes a saved connection); stories 5 and 3 invalidate a connection's entry on replace, delete, environment and policy changes before they answer. E02 story 2 flags undecryptable connections at startup; story 6 proves the per-connection flag, isolation, re-entry and canary re-creation.
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). The policy holds only `maxPageSize`, `timeoutSeconds`, `allowWrites` and `allowCount`; the write caps `maxInsertRows` / `maxAffectedRows` and the 10,000 ceiling are removed, and every write is limited to 1,000 rows by a core constant ([01 write limit](../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5)). A PATCH that still sends the removed fields follows the `UpdatePolicy` row of [10](../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1) and its P5 Note.
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections); no `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from each database's specification; verify with unit, mocked-driver and golden tests. A real-database test is opt-in (`[Trait("Category","RealDb")]`), runs only on a DevOps environment the user designates, and removes everything it created; open claims go to the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never block a story ([spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).
- Decision: 2026-12-14. The C# connect contract and its sequence diagram moved from story 1 to [01 connect endpoint contract](../../../arch-data-gateway/detail-design/01-connections.md#connect-endpoint-contract); stories keep requirements and rows only.
- Decision: 2026-12-14 (Decision Y9, user; closes open question S2; [01 API contract](../../../arch-data-gateway/detail-design/01-connections.md#api-contract)). The Save step stores the completed connection string: `POST /api/v1/connections` and a `PUT` with a new string open the target once, run `DetectAsync` and `IConnectionProvider.Complete`, and store the completed string with the detected version; a failed open or detect returns the categorized 422 code and stores nothing. `/connect` only displays the redacted form, and Retest does not re-store the string (stories 2 and 5).
- Decision: 2026-12-14 (Decision Y8, user; closes open question S1). The console policy form is deferred: the policy is changed through `PATCH /api/v1/connections/{id}/policy`, and the connection detail shows it read-only (story 3).
- Decision: 2026-12-14 (Decision Y1, user). An environment change applies at once with no confirmation step; the environment tag and the MCP badge are display only (story 3, REQ-13).
- Dropped: 2026-12-14 (Decision Z4, user; Decisions Z2 and Z3). This epic is superseded by the UI-visible slices U1–U9 (initiative epics 17–25). Its stories moved with `tickets.py move` (old story → new ref): 1 → 19.3, 2 → 19.5, 5 → 19.6, 3 → 19.7, 4 → 19.8, 6 → 19.9; story 3 keeps only the policy part, the environment parts are on the product roadmap (Decision Z2). The epic file is kept unchanged below as history; the requirements now live in the U-slice epics.
