---
type: epic
title: "Agents use the gateway through MCP (roadmap)"
parent: initiative-data-gateway-roadmap
covers: ["CAP-12"]
okrs: ["OKR-3"]
invariants: ["INV-1", "INV-2", "INV-5", "INV-7", "INV-8", "INV-9", "INV-15", "INV-16", "INV-19", "INV-22", "INV-24", "INV-26", "INV-27"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/07-mcp.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
after: []
refined: true
risk: high
---

# Agents use the gateway through MCP (roadmap)

> **On the product roadmap, not in release 1 (Decision Z2, 2026-12-14).** See [MCP Agent Access](../../../../docs/ProductRoadmap.md#mcp-agent-access) and the [roadmap container](../../initiative-data-gateway-roadmap.md). Not scheduled; the content below is kept as refined before the decision.

## Description

AI agents learn the schema, dry-run queries, write notes and, where the system mode allows, sample, read and write rows through the gateway's `/mcp` server, installed from a console page with an API key. The epic also verifies the flagged system store providers and keeps the non-blocking Real-DB claims list. Slice R7 of the [delivery slices](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices); PRD epic [E08](../../../prd-data-gateway/prd-data-gateway.md#epic-map).

## Outcome

An agent installed from the console learns and validates on any connection and executes only where the system mode allows, with no execution on a production connection in sandbox mode (OKR-3).

## OKRs

Copied from the PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs); each key result is pass/fail.

| ID | Measure | Baseline | Pass condition | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-3 | No agent execution on production in sandbox mode | The legacy API has no agent guard | While the system mode is `sandbox`, no MCP tool executes SQL on a connection whose environment is `production` | Server-side tests for each MCP sample, execute and mutate tool: production connection refused in sandbox mode; sandbox connection allowed; production mode allows both; at E08 acceptance | 3 |

## Invariants

Bound PRD invariants (initiative [Invariants](../../../initiative-data-gateway/initiative-data-gateway.md#invariants)); INV-25 is proven by the E01 story 1 architecture test.

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-5 — Page size:** IF a request asks for more than 1,000 rows per page or more than the connection's `maxPageSize`, THEN the gateway shall reject it with `page-size-exceeded`.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-8 — Insert write limit (Decision P5):** IF an insert carries more than 1,000 rows, THEN the gateway shall reject it with `write-limit-exceeded` before it generates any SQL.
- **INV-9 — Affected-row write limit (Decision P5):** IF an update, delete or upsert affects more than 1,000 rows, THEN the gateway shall roll back that write.
- **INV-15 — Dry run:** IF a request asks for a dry run, THEN the gateway shall return the compiled SQL without any call to the target database.
- **INV-16 — System-mode execution rule:** IF the system mode is `sandbox` and the connection environment is `production`, THEN the gateway shall refuse each MCP sample, execute and mutate tool call.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-22 — Store outage:** IF the system store is unavailable, THEN the data plane shall serve from its in-process read-through cache.
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.
- **INV-26 — Spec-first tests:** The default test command shall run without any database.
- **INV-27 — Real-database tests (Decision O2):** A real-database test shall run only on a DevOps-provided environment that the user designates.

## Requirements

PRD trace: CAP-12, CAP-2 (flagged providers), CAP-5 (MCP key list), CAP-1 (MCP install page), CAP-11 (MCP upsert), OKR-3, INV-1, INV-2, INV-5, INV-7, INV-8, INV-9, INV-15, INV-16, INV-19, INV-22, INV-24, INV-26, INV-27 (former FR-02, FR-11, FR-18, FR-19, FR-20, FR-24, FR-36, NFR-02, NFR-03, NFR-08, NFR-13, NFR-14; [id map](../../../prd-data-gateway/requirement-id-map.md)).

- **REQ-01 — Issue key:** WHEN an operator issues an MCP API key, the gateway shall show the key value once.
- **REQ-01 — Refuse key:** IF an `/mcp` request carries a missing, unknown or revoked key, THEN the gateway shall answer 401 with no MCP body.
- **REQ-01 — Allowlist:** IF a key's allowlist excludes a connection, THEN the gateway shall refuse each tool call on that connection with `connection-not-allowed`.
- **REQ-01 — List keys:** The gateway shall list MCP keys through the system-entity list contract without the key value.
- **REQ-02 — Learn:** WHEN an agent calls a learn tool on an allowed connection, the gateway shall answer from the current schema snapshot.
- **REQ-02 — Validate:** WHEN an agent calls `rdbms_validate_query`, the gateway shall return the dry-run SQL preview without any call to the target database.
- **REQ-02 — Annotate:** WHEN an agent calls an annotate tool, the gateway shall save the note with author `agent`.
- **REQ-03 — Execution rule:** IF the system mode is `sandbox` and the connection environment is `production`, THEN the gateway shall refuse each sample, execute and mutate call.
- **REQ-03 — Writes:** IF a mutate tool targets a connection whose policy disallows writes, THEN the gateway shall refuse the call with `writes-disabled`.
- **REQ-03 — Write limit (Decision P5):** IF a mutate tool call inserts or affects more than 1,000 rows, THEN the gateway shall return `write-limit-exceeded` with the database unchanged.
- **REQ-03 (OKR-3) — Refusal measurement:** WHEN the server-side MCP tests run, the test suite shall check each sample, execute and mutate tool in all four mode and environment combinations.
- **REQ-04 — Install page:** WHEN an operator issues a key on the console MCP page, the console shall fill the key into each client install recipe.
- **REQ-04 — Shown once:** WHEN the operator reloads the MCP page, the console shall show the recipes without the key value.
- **REQ-05 — Golden DDL:** The CI build shall prove the Firebird, MySQL and MariaDB store migrations equal their reviewed golden DDL scripts.
- **REQ-05 — Flag kept:** The gateway shall keep a flagged store provider experimental until its real-database claim is confirmed; there is no Oracle store provider while Oracle is ignored (Decision O1).
- **REQ-06 — Claims list:** The Real-DB claims list shall hold every claim that awaits a DevOps-provided database, by dialect in Decision O1 order.
- **REQ-06 — Designated runs:** WHEN the user designates claims on a DevOps-provided database, the agent shall run only those claims as opt-in tests.
- **REQ-06 — Cleanup:** WHEN a designated run ends, the test shall remove everything it created and report the evidence query result.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **1** [Issue and revoke MCP API keys](tickets/story-issue-and-revoke-mcp-keys.md) | Key API, `/mcp` host, key check, allowlist | REQ-01 | INV-19, INV-22 | none |
| **2** [Learn, validate and annotate through MCP tools](tickets/story-mcp-learn-validate-annotate.md) | Learn tools, shared dry run, agent notes, resources and prompts | REQ-02 | INV-1, INV-2, INV-15, INV-19 | none |
| **3** [Execute reads and mutations through MCP under the system mode rule](tickets/story-mcp-execute-under-system-mode.md) | Execution guard, read and sample tools, mutate tools under the 1,000-row write limit | REQ-03 | INV-1, INV-5, INV-7, INV-8, INV-9, INV-16, INV-19, INV-22 | OKR-3 |
| **4** [Install the MCP server from the console](tickets/story-mcp-install-page.md) | MCP page: key list, New key, recipes, mode | REQ-04 | INV-19, INV-24 | none |
| **5** [Verify flagged system store providers](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/story-operators-see-the-firebird-store-provider-verified.md) | Golden DDL, catalog flag, family check | REQ-05 | INV-19, INV-26 | none |
| **6** [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) | Register of 79 claims, cleanup evidence, run log | REQ-06 | INV-19, INV-27 | none |

## Done when

- The Verify line of stories 1–5 passes in CI without any database; story 6 is the non-blocking claims list and never a CI gate.
- OKR-3 passes: for each sample, execute and mutate tool, a production connection is refused in sandbox mode, a sandbox connection is allowed, and production mode allows both (story 3).
- The MCP mutate tools hold the 1,000-row write limit: 1,000 rows pass; a 1,001-row insert returns `write-limit-exceeded` with no target call; a 1,001-row update rolls back (INV-8, INV-9).
- MCP reads hold the page size of 1,000 rows (`page-size-exceeded`) and the 30 s command budget (INV-5, INV-7).
- Every claim that awaits a real database is in the claims list with an evidence query, and none blocks a story (INV-27).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: SSO or OAuth for MCP (API key until SSO).
- Non-goal: audit, telemetry, rate limit, blacklist, IAM integration and secure requests and connections (a later plan).
- Non-goal: per-connection write caps and any write ceiling (deferred by Decision P5).
- Non-goal: the Oracle store provider (Decision O1); database environment setup (Decision O2).
- Touch point: system mode, its read-through cache entry, the store migrations and the list contract — read by the guard, reused by the key API; owner: epic-gw-r2-system-store.
- Touch point: connection environment and policy (`allowWrites`, `maxPageSize`) — read by the guard and the mutate tools; owner: epic-gw-r3-connections.
- Touch point: dry run, schema projection and annotations — called in-process by the learn, validate and annotate tools; owner: epic-gw-r4-schema-and-monitoring.
- Touch point: GraphQL and OData read and write pipeline and shaping — called by the execute and mutate tools; owner: epic-gw-r5-query and epic-gw-r6-mutations.
- Touch point: each dialect pack's real-database rows — collected in the claims list; owner: each dialect pack epic.

## References

- parent — [initiative-data-gateway.md](../../../initiative-data-gateway/initiative-data-gateway.md), sections Capabilities, Invariants and Notes
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#epic-map), sections OKRs and E08
- architecture — [arch-data-gateway.md](../../../arch-data-gateway/arch-data-gateway.md#decisions-log), Decisions N3, O2, P4, P5; [Testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)
- design — [07-mcp.md](../../../arch-data-gateway/detail-design/07-mcp.md)
- design — [00-system-store-and-bootstrap.md](../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#flagged-store-providers-r7)
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#mcp-install), section MCP install
- research — [ef-store-probe-r6-1.md](../../../research-data-gateway/digests/ef-store-probe-r6-1.md)

## Notes

- Decision: 2026-12-14 (Decision N3). R7 replaces former epic S5 stories 1–4 (story 3 also carries the MCP mutate tools of former S6) and former S7 story 4 (now story 5).
- Decision: 2026-12-14 (Decision Q1). The epic lives under `initiative-data-gateway` as PRD epic E08 (entry id 8).
- Decision: 2026-12-14 (Decision P5, user). The MCP mutate tools use the fixed 1,000-row write limit (`Limits.MaxWriteRows`): an insert over 1,000 rows is refused before any SQL; an update, delete or upsert over 1,000 affected rows is rolled back; both return `write-limit-exceeded`. The per-connection caps of Decision P4 item 1 are superseded.
- Decision: 2026-12-14 (user, UX basis). Story 4's page follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 MCP install](../../../arch-data-gateway/detail-design/08-bff-and-client.md#mcp-install); no `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (source: 08 Pages, row R7 MCP install). The key-management screen stays in story 4, because the key list, the New key sheet and Revoke live on the MCP install page that story 4 builds; story 1 is accepted through the API and an in-process MCP client.
- Decision: 2026-12-14 (source: 07 Authentication, Revoke row; 10 error-code registry). Re-revoking a key returns 404 `mcp-key-not-found` (story 1 aligned to the design).
- Decision: 2026-12-14 (source: 00 Bootstrap configuration; 07 Install page). An unset `RDBMS_PUBLIC_URL` falls back to the request scheme and host (story 4 aligned to the design).
- Decision: 2026-12-14 (source: 00 Data-plane read cache, row "MCP key"). The MCP key cache entry is keyed by the secret hash (story 1 aligned to the design). Story 1 registers this entry in the E02 story 4 read-through cache kernel and invalidates it on revoke.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Stories use golden SQL, golden DDL and mocked drivers; story 5's Verify is CI-only, and its designated real-database runs are claims AC5-8 and AC5-9 of story 6. Story 6 is `hitl`, never blocks a story, and holds 79 claims after adding RDB-MY-7 and one console end-to-end claim per non-reference dialect pack (R7-CON-SA … R7-CON-SS08). This line replaces the earlier refinement and count notes.
- Decision: 2026-12-14 (sequencing). Cross-epic prerequisites are pinned on the entries: story 1 after "2.1", "2.4", "4.2"; story 2 after "5.2", "5.4"; story 3 after "7.1", "7.2", "2.4", "4.3"; story 4 after "1.2", "2.4"; story 5 after "2.1", "4.2", "5.3", "5.6"; story 6 has none.
- Decision: 2026-12-14 (contracts). The key contract, the tool schemas, `McpInfoDto` and the recipes moved from the stories to [07](../../../arch-data-gateway/detail-design/07-mcp.md); the store verification layout moved to [00](../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#flagged-store-providers-r7).
- Decision: 2026-12-14 (Decision Z2, user). This epic is on the product roadmap, not in release 1; it moved from `initiative-data-gateway` to `initiative-data-gateway-roadmap` with its stories and ids. Every entry carries an `unknown`, so the board never offers it until the user brings it back.
- Decision: 2026-12-14 (product owner). Release-1 prerequisites removed from `after` because they live in another container (new refs in `initiative-data-gateway`): story 1 waited on 18.1, 18.4, 19.5; story 2 waited on 21.6, 20.4; story 3 waited on 23.4, 23.5, 18.4, 19.7; story 4 waited on 17.2, 18.4. Re-pin them when the epic returns.
- Dropped: REQ-05, REQ-06 — moved to release 1 with their stories: old story 5 (flagged store providers, Firebird part) is story 25.5 and old story 6 (Real-DB claims list) is spike 25.6 of [Firebird end to end](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/epic-gw-u9-firebird-end-to-end.md) (Decisions Z3 and Z4); the `mysql` and `mariadb` store-provider parts return with their dialect packs.
