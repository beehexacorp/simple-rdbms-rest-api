---
type: epic
title: "Operators run the gateway on a configured system store and edit its settings"
parent: initiative-data-gateway
covers: ["E02", "CAP-2", "CAP-3", "CAP-4", "CAP-5"]
okrs: ["OKR-1", "OKR-2"]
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
refined: true
risk: high
---

# Operators run the gateway on a configured system store and edit its settings

## Description

The gateway runs with zero configuration on a SQLite system store, protects secrets with a machine-bound key ring, lets an operator move to PostgreSQL or SQL Server through a restart-only setup wizard (Firebird shown as experimental), and keeps runtime settings editable in the console. Slice U2 of the [data gateway plan](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) (Decision Z4); it owns CAP-2, CAP-3, CAP-4 and the CAP-5 list kernel of the [PRD](../../../prd-data-gateway/prd-data-gateway.md#e02-system-store-key-ring-and-settings-u2). The shared list contract and the data-plane read-through cache that later slices reuse ship here.

## Outcome

An operator starts the gateway with no environment variables, sees the SQLite store and the key ring card (✅ `OK` / ⚠️ `Mismatch`) on the Setup page, switches to another store through the wizard and a restart, and lists, searches, filters and edits settings on the Settings page, all by clicking in the console.

## OKRs

Copied from the PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs); pass/fail, verified by tests. This epic owns the E02 part of each measurement.

| ID | Measure | Baseline | Pass condition | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-1 | Zero-config start | No gateway exists | The first run with no environment variables creates the SQLite store, runs the migrations and serves the console | Start test on an empty data dir: health shows `provider=sqlite, source=default`, every migration is applied (the console load through the BFF is story 17.1) | 18.1 |
| OKR-2 | Paging with no duplicate or skipped rows | The legacy API has no cursor paging | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once | System-entity list part: a contract test pages 1,003 rows with duplicate sort keys and returns each id once | 18.4 |

## Invariants

- **INV-5 — Page size:** IF a request asks for more than 1,000 rows per page or more than the connection's `maxPageSize`, THEN the gateway shall reject the request with `page-size-exceeded`.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-22 — Store outage:** IF the system store is unavailable, THEN the data plane shall serve from its in-process read-through cache.
- **INV-27 — Real-database tests (Decision O2):** A real-database test shall run only on a DevOps-provided environment that the user designates.

## Requirements

PRD trace: CAP-2, CAP-3, CAP-4, CAP-5, OKR-1, OKR-2, INV-5, INV-19, INV-22, INV-27 (former FR-01–FR-06, FR-11 kernel, FR-24, NFR-02, NFR-03, NFR-13, NFR-14) ([PRD](../../../prd-data-gateway/prd-data-gateway.md#e02-system-store-key-ring-and-settings-u2), [id map](../../../prd-data-gateway/requirement-id-map.md)).

- **E02-REQ-01 — Create store:** WHEN the gateway starts with no store settings, the gateway shall create the SQLite store `{dataDir}/rdbms.db`.
- **E02-REQ-01 — Migrate:** WHEN the gateway opens the store, the gateway shall apply every pending migration under the migration lock.
- **E02-REQ-01 — Store-ready:** WHEN the migrations succeed, the gateway shall raise store-ready once.
- **E02-REQ-01 — Store health:** The gateway shall report the store provider, source, state and latest migration on `GET /api/v1/system/health`.
- **E02-REQ-01 — Store unreachable:** IF the store cannot be opened at boot, THEN the gateway shall stay up and retry with backoff.
- **E02-REQ-01 — Store status:** The console setup page shall show the store provider, source, latest migration and state.
- **E02-REQ-01 (OKR-1) — Zero-config measurement:** WHEN the start test runs on an empty data dir, the health API shall show `provider=sqlite`, `source=default` and every migration applied.
- **E02-REQ-02 — Key ring location:** The gateway shall keep its key ring under `{dataDir}/keys`, never in the system store.
- **E02-REQ-02 — Startup order:** The gateway shall load the key ring, open the store, migrate, create the canary if missing, then verify the canary.
- **E02-REQ-02 — Container guard:** IF the gateway runs in a container without a mounted master key outside dev mode, THEN the gateway shall refuse to start.
- **E02-REQ-03 — Mismatch start:** IF the canary fails, THEN the gateway shall keep starting and report `keyRing.canary = mismatch` on health.
- **E02-REQ-03 — Flag connections:** IF the canary fails, THEN the gateway shall flag each connection it cannot decrypt `credentials-unreadable`.
- **E02-REQ-03 — Key ring card:** WHEN health reports a canary mismatch, the console shall show ⚠️ `Mismatch` on the Key ring card.
- **E02-REQ-04 — Test store:** WHEN an operator tests a candidate store, the gateway shall return the provider version or 422 `store-test-failed`.
- **E02-REQ-04 — Save store:** WHEN an operator saves a tested store, the gateway shall migrate the candidate before it writes `{dataDir}/system.env`.
- **E02-REQ-04 — Keep previous:** WHEN the gateway writes `system.env`, the gateway shall keep the previous file as `system.env.prev`.
- **E02-REQ-04 — Restart only:** WHILE the gateway has not restarted after a save, the gateway shall keep serving on the previous store.
- **E02-REQ-04 — Env precedence:** IF a process environment variable sets the store, THEN the gateway shall report `overriddenByProcessEnv: true` on save.
- **E02-REQ-04 — Providers:** The setup wizard shall offer SQLite, PostgreSQL and SQL Server as verified providers and Firebird as experimental.
- **E02-REQ-04 — Wizard:** WHEN an operator chooses to configure the store, the console shall run the five-step setup wizard.
- **E02-REQ-05 — List settings:** WHEN a caller lists settings, the gateway shall return the settings catalog keys through the list contract.
- **E02-REQ-05 — Update setting:** WHEN a setting update carries a matching `If-Match` and a valid value, the gateway shall store the value.
- **E02-REQ-05 — Settings page:** The console Settings page shall list, search, filter and edit the catalog settings.
- **E02-REQ-06 — List contract:** The gateway shall implement the system-entity list contract once, for `q`, `filter`, `orderBy`, `first` and `after`.
- **E02-REQ-06 — Page size:** IF a list request sets `first` above 1,000, THEN the gateway shall return 400 `page-size-exceeded`.
- **E02-REQ-06 (OKR-2) — List paging measurement:** WHEN a contract test pages 1,003 rows with duplicate sort keys, the list kernel shall return each id exactly once.
- **E02-REQ-07 — Read-through cache:** WHILE the store is up, the data plane shall fill each missing cache entry from the store.
- **E02-REQ-07 — Served from cache:** IF the store is down and the entry is cached, THEN the data plane shall serve the cached entry.
- **E02-REQ-07 — Uncached entry:** IF the store is down and the entry is not cached, THEN the data plane shall return 503 `store-unavailable` for that request.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **18.1** [Start with zero config on a SQLite system store](tickets/story-start-with-zero-config.md) | U2 — SQLite store, migrations and lock, store-ready, boot retry, health store section, setup page store status | E02-REQ-01 | none | OKR-1 |
| **18.2** [Protect secrets with a machine-bound key ring](tickets/story-protect-secrets-with-key-ring.md) | U2 — key ring, protector per OS, container guard, canary and mismatch, Key ring card; per-connection flag proven by story 19.9 | E02-REQ-02, E02-REQ-03 | INV-19 | none |
| **18.3** [Configure the system store from the setup wizard](tickets/story-switch-system-store.md) | U2 — store test and save API, `system.env` and `system.env.prev`, restart-only switch, Firebird flagged as experimental, five-step wizard | E02-REQ-04 | INV-19, INV-27 | none |
| **18.4** [Operators read and change runtime settings](tickets/story-read-and-change-runtime-settings.md) | U2 — settings API and Settings page, list contract kernel, data-plane read-through cache kernel | E02-REQ-05, E02-REQ-06, E02-REQ-07 | INV-5, INV-22 | OKR-2 |

## Done when

- OKR-1 (E02 part) passes: the start test on an empty data dir shows `provider=sqlite`, `source=default` and every migration applied.
- OKR-2 (E02 part) passes: the list-kernel contract test returns each of 1,003 rows exactly once across cursor pages.
- In the console, the Setup page shows the store and the Key ring card, the wizard switch applies only after a restart (Firebird marked experimental), and the Settings page searches, filters and edits a setting.
- With the store down, a cached entry is served and an uncached one returns 503 `store-unavailable` (INV-22).
- The default test command runs without any database (INV-26); the designated PostgreSQL store test is on the Real-DB claims list (INV-27).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the story 17.1 architecture test.

## Boundaries

- Non-goal: background job engine and job management (U8, stories 24.1 and 24.2).
- Non-goal: target connections and their recovery after a key mismatch (U3; recovery is story 19.9).
- Non-goal: verification of the flagged Firebird store provider (story 25.5 in U9); there is no Oracle store provider while Oracle is set aside (Decisions O1 and Z3).
- Non-goal (Product Roadmap, Decisions Z2 and Z3): the system mode API, mode bar and switch, the `system.mode` setting and seed, the mode and MCP key cache entries; the `mysql` and `mariadb` store providers.
- Non-goal: data copy between stores; a data-migration guarantee across machines (decision 2026-12-12).
- Non-goal: Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests or connections (deferred to a later plan, decision 2026-12-12).
- Touch point: data-plane read-through cache kernel — consumed by U3 (connection entry, stories 19.6 and 19.7) and U4 (current snapshot entry, stories 20.1 and 20.4); owner: epic-gw-u2-system-store-and-settings.
- Touch point: key ring and Data Protection purposes — consumed by U3 (connection data keys) and U6 (cursor signing); owner: epic-gw-u2-system-store-and-settings.
- Touch point: system-entity list kernel — consumed by the U3, U4 and U8 lists; owner: epic-gw-u2-system-store-and-settings.
- Touch point: the Setup and Settings pages — replace the "Arrives in U2" empty states of story 17.2; owner: epic-gw-u1-console-shell-and-health (frame).

## References

- parent — [initiative-data-gateway.md](../../initiative-data-gateway.md), sections Capabilities, Invariants
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#e02-system-store-key-ring-and-settings-u2), sections OKRs, Invariants, E02: System store, key ring and settings (U2)
- design — [00-system-store-and-bootstrap.md](../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#startup-sequence), sections Startup sequence, Store switch sequence, Flagged store providers, Settings key catalog, Data-plane read cache, Key management
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#setup-wizard), sections Pages, Setup wizard
- design — [10-minimal-api-catalog.md](../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1), sections Control plane, Error-code registry
- design — [11-system-entity-list-contract.md](../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#request), sections Request, Cursor, Errors, Console behavior
- design — [09-structure-fsd-ddd.md](../../../arch-data-gateway/detail-design/09-structure-fsd-ddd.md#backend-fsd--ddd), section Backend FSD + DDD
- architecture — [arch-data-gateway.md](../../../arch-data-gateway/arch-data-gateway.md#decisions-log), sections Decisions log (A, C, L, N3, O1, O2, Z2–Z5), Delivery slices (U2 row), Testing policy

## Notes

- Decision: 2026-12-14 (Decisions Z2–Z5, user; re-cut into slice U2). This epic absorbs old E02 stories 1, 2 and 3 (now stories 18.1, 18.2 and 18.3) and old E02 story 4 (now story 18.4, retitled "Operators read and change runtime settings") without the system-mode API, mode bar, default mode seed, OKR-3 read-after-write measurement and the mode and MCP key cache entries, which are on the Product Roadmap (Z2). Old REQ-05 is dropped; settings, list contract and cache are now E02-REQ-05, E02-REQ-06 and E02-REQ-07. Store providers (Z3): SQLite, PostgreSQL and SQL Server verified, Firebird flagged until story 25.5; `mysql` and `mariadb` are roadmap. Release-1 OKRs are OKR-1 and OKR-2 (Z5).
- Decision: 2026-12-12 Decisions A (key mismatch, export bundle removed), C (one port, `hexasync.bff`) and L (restart-only store switch; item 6 read-through cache) apply; see the [spine decisions log](../../../arch-data-gateway/arch-data-gateway.md#decisions-log).
- Decision: 2026-12-14 (Decision N3). Replaces former epic S0: former S0 stories 1–4 moved here, the shell went to U1, background jobs went to U8.
- Decision: 2026-12-14 (product owner, validation report R2). Story 18.3 waits on story 18.2: it encrypts `system.env` under the key ring's `store-connection` purpose, and both change the startup sequence.
- Decision: 2026-12-14 (source: design 00 Data-plane read cache; spine Decision L item 6). Story 18.4 owns the INV-22 read-through cache kernel, proven on a test entry; U3 and U4 add their own entries and invalidations.
- Decision: 2026-12-14 (handoff with story 19.9). Story 18.2 sets the canary mismatch and the startup flag step; [story 19.9](../epic-gw-u3-connect-to-postgresql/tickets/story-developers-recover-connections-after-a-key-mismatch.md) proves the per-connection `credentials-unreadable` flag and the re-entry, because connection rows arrive with U3.
- Decision: 2026-12-14 (cross-slice pins). Story 18.1 waits on stories 17.1 and 17.2 (health API, app frame and the setup page route); story 18.4 waits on story 17.2 (the Settings page route it fills).
- Decision: 2026-12-14 (user, UX basis, initiative Notes). The console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24); screens and states are those of [08](../../../arch-data-gateway/detail-design/08-bff-and-client.md#pages). No `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (PRD id reshape). Local invariants replaced by PRD ids: "Legacy untouched" → INV-25 (proven by story 17.1); "No secrets out" → INV-19; "Hard limits" → INV-5 for the list kernel. U2 has no write path, so the write limit (INV-8, INV-9) does not apply.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Default tests use SQLite in a temp directory and mocked providers; the one designated real-database test (story 18.3) runs only on a DevOps-provided environment, removes what it created and is listed in the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md).
- Decision: 2026-12-14 (product owner, Decision Z4 re-cut). Requirement ids renumbered from the old epic-local ids: old system store epic REQ-01 → E02-REQ-01, REQ-02 → E02-REQ-02, REQ-03 → E02-REQ-03, REQ-04 → E02-REQ-04, REQ-06 → E02-REQ-05, REQ-07 → E02-REQ-06, REQ-08 → E02-REQ-07. Old ids not listed are on the product roadmap or belong to another slice.
