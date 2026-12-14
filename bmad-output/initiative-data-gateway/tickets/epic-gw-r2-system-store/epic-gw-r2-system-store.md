---
type: epic
title: "Operators run the gateway on a configured system store"
parent: initiative-data-gateway
covers: ["E02", "CAP-2", "CAP-3", "CAP-4", "CAP-5"]
okrs: ["OKR-1", "OKR-2", "OKR-3"]
invariants: ["INV-5", "INV-19", "INV-22", "INV-27"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/09-structure-fsd-ddd.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md
after: []
status: dropped
refined: true
risk: high
---

# Operators run the gateway on a configured system store

> **Dropped 2026-12-14 (Decision Z4).** Superseded by the release-1 slices U1–U9; see the [initiative](../../initiative-data-gateway.md) and the Notes below. Kept as history.

## Description

The gateway runs with zero configuration on a SQLite system store, protects secrets with a machine-bound key ring, lets an operator move to PostgreSQL or SQL Server through a restart-only setup wizard, and keeps the system mode and runtime settings editable in the console. Slice R2 of the [data gateway plan](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) (Decision N3); it owns CAP-2, CAP-3, CAP-4 and the CAP-5 list kernel of the [PRD](../../../prd-data-gateway/prd-data-gateway.md#epic-map).

## Outcome

An operator starts the gateway with no environment variables, sees the SQLite store and key ring status in the console, switches to another store through the wizard and a restart, switches the system mode with one click (no confirmation step, Decision Y1) and edits a setting, all by clicking in the console.

## OKRs

Copied from the PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs); pass/fail, verified by tests. This epic owns the E02 part of each measurement.

| ID | Measure | Baseline | Pass condition | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-1 | Zero-config start | No gateway exists | The first run with no environment variables creates the SQLite store, runs the migrations and serves the console | Start test on an empty data dir: health shows `provider=sqlite, source=default`, every migration is applied (the console load through the BFF is E01 story 1) | 1 |
| OKR-2 | Paging with no duplicate or skipped rows | The legacy API has no cursor paging | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once | System-entity list part: a contract test pages 1,003 rows with duplicate sort keys and returns each id once | 4 |
| OKR-3 | No agent execution on production in sandbox mode | The legacy API has no agent guard | While the system mode is `sandbox`, no MCP tool executes SQL on a connection whose environment is `production` | System mode part: a fresh store reads `sandbox`, and a mode change reaches the next cached mode read (the MCP refusal tests are E08 story 3) | 4 |

## Invariants

- **INV-5 — Page size:** IF a request asks for more than 1,000 rows per page, THEN the gateway shall reject the request with `page-size-exceeded`.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-22 — Store outage:** IF the system store is unavailable, THEN the data plane shall serve from its in-process read-through cache.
- **INV-27 — Real-database tests (Decision O2):** A real-database test shall run only on a DevOps-provided environment that the user designates.

## Requirements

PRD trace: CAP-2, CAP-3, CAP-4, CAP-5, OKR-1, OKR-2, OKR-3, INV-5, INV-19, INV-22, INV-27 (former FR-01–FR-06, FR-11 kernel, FR-24, NFR-02, NFR-03, NFR-13, NFR-14) ([PRD](../../../prd-data-gateway/prd-data-gateway.md), [id map](../../../prd-data-gateway/requirement-id-map.md)).

- **REQ-01 — Create store:** WHEN the gateway starts with no store settings, the gateway shall create the SQLite store `{dataDir}/rdbms.db`.
- **REQ-01 — Migrate:** WHEN the gateway opens the store, the gateway shall apply every pending migration under the migration lock.
- **REQ-01 — Store-ready:** WHEN the migrations succeed, the gateway shall raise store-ready once.
- **REQ-01 — Store health:** The gateway shall report the store provider, source, state and latest migration on `GET /api/v1/system/health`.
- **REQ-01 — Store unreachable:** IF the store cannot be opened at boot, THEN the gateway shall stay up and retry with backoff.
- **REQ-01 — Store status:** The console setup page shall show the store provider, source, latest migration and state.
- **REQ-01 (OKR-1) — Zero-config measurement:** WHEN the start test runs on an empty data dir, the health API shall show `provider=sqlite`, `source=default` and every migration applied.
- **REQ-02 — Key ring location:** The gateway shall keep its key ring under `{dataDir}/keys`, never in the system store.
- **REQ-02 — Startup order:** The gateway shall load the key ring, open the store, migrate, create the canary if missing, then verify the canary.
- **REQ-02 — Container guard:** IF the gateway runs in a container without a mounted master key outside dev mode, THEN the gateway shall refuse to start.
- **REQ-03 — Mismatch start:** IF the canary fails, THEN the gateway shall keep starting and report `keyRing.canary = mismatch` on health.
- **REQ-03 — Flag connections:** IF the canary fails, THEN the gateway shall flag each connection it cannot decrypt `credentials-unreadable`.
- **REQ-03 — Key ring card:** WHEN health reports a canary mismatch, the console shall show ⚠️ `Mismatch` on the Key ring card.
- **REQ-04 — Test store:** WHEN an operator tests a candidate store, the gateway shall return the provider version or 422 `store-test-failed`.
- **REQ-04 — Save store:** WHEN an operator saves a tested store, the gateway shall migrate the candidate before it writes `{dataDir}/system.env`.
- **REQ-04 — Keep previous:** WHEN the gateway writes `system.env`, the gateway shall keep the previous file as `system.env.prev`.
- **REQ-04 — Restart only:** WHILE the gateway has not restarted after a save, the gateway shall keep serving on the previous store.
- **REQ-04 — Env precedence:** IF a process environment variable sets the store, THEN the gateway shall report `overriddenByProcessEnv: true` on save.
- **REQ-04 — Wizard:** WHEN an operator chooses to configure the store, the console shall run the five-step setup wizard.
- **REQ-05 — Default mode:** WHEN the store is first seeded, the gateway shall set the system mode to `sandbox`.
- **REQ-05 — Set mode:** WHEN `PUT /api/v1/system/mode` carries a matching `If-Match`, the gateway shall store the mode, the change time and the caller kind.
- **REQ-05 — Mode concurrency:** IF `If-Match` is missing or stale on a mode change, THEN the gateway shall return 428 or 412.
- **REQ-05 — Mode bar:** WHEN an operator switches the system mode in the mode bar, in either direction, the console shall send the change at once with no confirmation step (Decision Y1).
- **REQ-05 (OKR-3) — Mode read after write:** WHEN a mode change returns 200, the gateway shall return the new mode to the next cached mode read.
- **REQ-06 — List settings:** WHEN a caller lists settings, the gateway shall return the catalog keys through the list contract without `system.mode`.
- **REQ-06 — Update setting:** WHEN a setting update carries a matching `If-Match` and a valid value, the gateway shall store the value.
- **REQ-06 — Settings page:** The console Settings page shall list, search, filter and edit the catalog settings.
- **REQ-07 — List contract:** The gateway shall implement the system-entity list contract once, for `q`, `filter`, `orderBy`, `first` and `after`.
- **REQ-07 — Page size:** IF a list request sets `first` above 1,000, THEN the gateway shall return 400 `page-size-exceeded`.
- **REQ-07 (OKR-2) — List paging measurement:** WHEN a contract test pages 1,003 rows with duplicate sort keys, the list kernel shall return each id exactly once.
- **REQ-08 — Read-through cache:** WHILE the store is up, the data plane shall fill each missing cache entry from the store.
- **REQ-08 — Served from cache:** IF the store is down and the entry is cached, THEN the data plane shall serve the cached entry.
- **REQ-08 — Uncached entry:** IF the store is down and the entry is not cached, THEN the data plane shall return 503 `store-unavailable` for that request.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **1** [Start with zero config on a SQLite system store](../epic-gw-u2-system-store-and-settings/tickets/story-start-with-zero-config.md) | SQLite store, migrations and lock, store-ready, boot retry, health store section, setup page store status | REQ-01 | none | OKR-1 |
| **2** [Protect secrets with a machine-bound key ring](../epic-gw-u2-system-store-and-settings/tickets/story-protect-secrets-with-key-ring.md) | Key ring, protector per OS, container guard, canary and mismatch, Key ring card; per-connection flag proven by E04 story 6 | REQ-02, REQ-03 | INV-19 | none |
| **3** [Configure the system store from the setup wizard](../epic-gw-u2-system-store-and-settings/tickets/story-switch-system-store.md) | Store test and save API, `system.env` and `system.env.prev`, restart-only switch, flagged providers, five-step wizard | REQ-04 | INV-19, INV-27 | none |
| **4** [Read and change system mode and settings](../epic-gw-u2-system-store-and-settings/tickets/story-read-and-change-runtime-settings.md) | Mode API and mode bar switch, settings API and Settings page, list contract kernel, data-plane read-through cache kernel | REQ-05, REQ-06, REQ-07, REQ-08 | INV-5, INV-22 | OKR-2, OKR-3 |

## Done when

- OKR-1 (E02 part) passes: the start test on an empty data dir shows `provider=sqlite`, `source=default` and every migration applied.
- OKR-2 (E02 part) passes: the list-kernel contract test returns each of 1,003 rows exactly once across cursor pages.
- OKR-3 (E02 part) passes: a fresh store reads `sandbox`, and a mode change reaches the next cached mode read.
- The setup page, the wizard, the mode bar and the Settings page work end to end in the console; the wizard switch applies only after a restart.
- With the store down, a cached entry is served and an uncached one returns 503 `store-unavailable` (INV-22).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: background job engine and job management (E05, Decision N3).
- Non-goal: target connections and their recovery after a key mismatch (E04; recovery is E04 story 6).
- Non-goal: verification of the flagged store providers MySQL, MariaDB and Firebird (E08 story 5); there is no Oracle store provider while Oracle is ignored (Decision O1).
- Non-goal: data copy between stores; a data-migration guarantee across machines (decision 2026-12-12).
- Non-goal: Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests or connections (deferred to a later plan, decision 2026-12-12).
- Touch point: data-plane read-through cache kernel — consumed by E04 (connection entry), E05 (current snapshot entry) and E08 (MCP key entry); owner: epic-gw-r2-system-store.
- Touch point: key ring and Data Protection purposes — consumed by E04 (connection data keys) and E06 (cursor signing); owner: epic-gw-r2-system-store.
- Touch point: system-entity list kernel — consumed by E04, E05 and E08 lists; owner: epic-gw-r2-system-store.

## References

- parent — [initiative-data-gateway.md](../../initiative-data-gateway.md), sections Capabilities, Invariants
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#epic-map), sections OKRs, Invariants, E02
- design — [00-system-store-and-bootstrap.md](../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#startup-sequence), sections Startup sequence, Store switch sequence, Data-plane read cache, System mode, Key management
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#setup-wizard), sections Pages, Setup wizard, System mode switch
- design — [10-minimal-api-catalog.md](../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1), sections Control plane, Error-code registry
- design — [11-system-entity-list-contract.md](../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#request), sections Request, Cursor, Errors, Console behavior
- design — [09-structure-fsd-ddd.md](../../../arch-data-gateway/detail-design/09-structure-fsd-ddd.md#backend-fsd--ddd), section Backend FSD + DDD
- architecture — [arch-data-gateway.md](../../../arch-data-gateway/arch-data-gateway.md#decisions-log), sections Decisions log (A, C, L, N3, O1, O2), Testing policy

## Notes

- Decision: 2026-12-12 Decisions A (key mismatch, export bundle removed), C (one port, `hexasync.bff`) and L (restart-only store switch; item 6 read-through cache) apply; see the [spine decisions log](../../../arch-data-gateway/arch-data-gateway.md#decisions-log).
- Decision: 2026-12-14 (Decision N3). Replaces former epic S0: former S0 stories 1–4 moved here, the shell went to E01, background jobs went to E05. REQ ids renumbered then (old REQ-04/05 → REQ-02/03, REQ-06 → REQ-04, REQ-07/08/09 → REQ-05/06/07).
- Decision: 2026-12-14 (product owner, validation report R2). Story 3 waits on story 2: it encrypts `system.env` under the key ring's `store-connection` purpose, and both change the startup sequence.
- Decision: 2026-12-14 (source: design 00 Data-plane read cache; spine Decision L item 6). Story 4 owns the INV-22 read-through cache kernel with the system mode entry; REQ-08 added. E04, E05 and E08 add their own entries and invalidations.
- Decision: 2026-12-14 (handoff with E04 story 6). Story 2 sets the canary mismatch and the startup flag step; [E04 story 6](../epic-gw-u3-connect-to-postgresql/tickets/story-developers-recover-connections-after-a-key-mismatch.md) proves the per-connection `credentials-unreadable` flag and the re-entry, because connection rows arrive with E04.
- Decision: 2026-12-14 (cross-epic pins). Story 1 waits on E01 stories 1 and 2 ("1.1", "1.2": health API, app frame and the setup page route); story 4 waits on E01 story 2 ("1.2": the mode bar placeholder and the Settings page route it replaces).
- Decision: 2026-12-14 (user, UX basis, initiative Notes). The console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24); screens and states are those of [08](../../../arch-data-gateway/detail-design/08-bff-and-client.md#pages). No `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (PRD id reshape). Local invariants replaced by PRD ids: "Legacy untouched" → INV-25 (proven by E01 story 1); "No secrets out" → INV-19; "Hard limits" → INV-5 for the list kernel. E02 has no write path, so the write limit (INV-8, INV-9) does not apply.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Default tests use SQLite in a temp directory and mocked providers; the one designated real-database test (story 3) runs only on a DevOps-provided environment, removes what it created and is listed in the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md).
- Dropped: 2026-12-14 (Decision Z4, user; Decisions Z2 and Z3). This epic is superseded by the UI-visible slices U1–U9 (initiative epics 17–25). Its stories moved with `tickets.py move` (old story → new ref): 1 → 18.1, 2 → 18.2, 3 → 18.3, 4 → 18.4. The epic file is kept unchanged below as history; the requirements now live in the U-slice epics.
