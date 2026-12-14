---
id: 1
type: story
title: "Start with zero config on a SQLite system store"
parent: "epic-gw-r2-system-store"
covers: ["REQ-01"]
okrs: ["OKR-1"]
invariants: []
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/09-structure-fsd-ddd.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: ["1.1", "1.2"]
refined: true
hitl: false
risk: medium
---

# Start with zero config on a SQLite system store

## Description

An operator starts the gateway with no configuration and it runs on a migrated SQLite system store; health and the console setup page show which store is in use and whether it is ready.

## Requirements

- **REQ-01 — Create store:** WHEN the gateway starts with no `RDBMS_STORE_*` variable and no `system.env`, the gateway shall create `{dataDir}/rdbms.db`.
- **REQ-01 — Migrate:** WHEN the gateway opens the store, the gateway shall apply every pending migration, starting with `R2_SystemStore`.
- **REQ-01 — Migration lock:** WHILE a migration runs, the gateway shall hold the file lock `{dataDir}/migrate.lock`.
- **REQ-01 — Second process:** IF a second gateway process finds the migration file lock held, THEN that process shall wait instead of migrating.
- **REQ-01 — Stale lock row:** IF the gateway holds the file lock and finds a leftover `__EFMigrationsLock` row, THEN the gateway shall delete the row before migrating.
- **REQ-01 — Stale lock log:** WHEN the gateway deletes a leftover lock row, the gateway shall log `stale-migration-lock-cleared`.
- **REQ-01 — Store-ready:** WHEN the migrations succeed, the gateway shall raise store-ready once.
- **REQ-01 — Store routes unavailable:** WHILE no store is usable, the gateway shall return 503 `store-unavailable` on store routes.
- **REQ-01 — Setup routes:** WHILE no store is usable, the gateway shall keep answering the setup, health and settings routes.
- **REQ-01 — Boot retry:** IF the store cannot be opened at boot, THEN the gateway shall stay up and retry with backoff: 1 s, doubling, capped at 60 s.
- **REQ-01 — No fallback:** IF the store cannot be opened at boot, THEN the gateway shall not fall back to another store.
- **REQ-01 — Readiness:** WHILE the store is unavailable, the gateway shall answer `/readyz` with 503.
- **REQ-01 — SQLite volume:** IF `{dataDir}` is on a network file system, THEN the gateway shall log a warning that SQLite needs a local volume.
- **REQ-01 — Store health:** The gateway shall report `store.provider`, `store.source`, `store.state` and the latest migration id on `GET /api/v1/system/health`.
- **REQ-01 — Store status:** The console setup page shall show the store provider, source, latest migration and ✅ `Ready` / ❌ `Unavailable` with icon and text.
- **REQ-01 — Default-store banner:** WHEN health reports `store.source = default`, the console setup page shall offer to switch the system store.
- **REQ-01 (OKR-1) — Zero-config measurement:** WHEN the start test runs on an empty data dir, the health API shall show `provider=sqlite`, `source=default` and every migration applied.

## Invariants & Boundaries

- Binding invariants: none beyond the epic; INV-25 is proven by the E01 story 1 architecture test.
- Must not change: the health fields, probes and app frame of E01 story 1.
- Out of scope: the key ring and canary (story 2); the store switch wizard (story 3); the job scheduler that subscribes to store-ready (E05).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 create, migrate, OKR-1 | Empty `{dataDir}`, no env | `rdbms.db` exists; health shows `provider=sqlite`, `source=default`, `state=ready` and the latest migration id; every migration is in the history table | Integration test (WebApplicationFactory, SQLite in a temp dir) |
| REQ-01 migration lock, second process | Two processes start on one `{dataDir}` | One migrates, the other waits; no duplicate-migration error | Integration test (SQLite) |
| REQ-01 stale lock row, log | Insert a `__EFMigrationsLock` row, then start | Row deleted; `stale-migration-lock-cleared` logged; migrations applied | Integration test (SQLite) |
| REQ-01 store-ready | Fresh start with a test subscriber | The subscriber receives store-ready exactly once, after the last migration | Integration test |
| REQ-01 boot retry, no fallback, readiness, store routes, setup routes | `RDBMS_STORE_PROVIDER=postgres` with a stubbed store factory that fails to open; fake clock | Process stays up; retries at 1, 2, 4 … 60 s; health 200 with `state=unavailable`; `/readyz` 503; a store route returns 503 `store-unavailable`; setup routes answer; no other store is opened | Integration test (mocked provider) |
| REQ-01 SQLite volume | Mount probe stubbed to report `{dataDir}` on NFS | Warning logged that SQLite needs a local volume; start continues | Unit (stubbed mount probe) |
| REQ-01 store health | `GET /api/v1/system/health` after start | `store.provider`, `store.source`, `store.state`, latest migration id present | API test |
| REQ-01 store status, banner | Console setup page on a fresh gateway | SQLite, Default, the latest migration, ✅ `Ready`, and the offer "Running on built-in SQLite. Switch the system store?" | Playwright |
| REQ-01 store status unavailable | Console setup page while the stub store fails | ❌ `Unavailable` with icon and text | Playwright (stub gateway) |

Verify: Start the gateway against an empty data dir with no environment variables: `GET /api/v1/system/health` shows provider sqlite, source default, state ready and the latest migration, and the console setup page shows the SQLite store with ✅ Ready and the offer to switch the store.

## References

- parent — [epic-gw-r2-system-store.md](../epic-gw-r2-system-store.md), section Requirements
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#startup-sequence), sections Bootstrap configuration, Startup sequence, Store readiness and the job scheduler, Migration locks and partial DDL recovery, Data model (migrations per slice)
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#setup-wizard), section Setup wizard (Banner, Store status)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1), sections Control plane (GetHealth), Data plane (Probes)
- related — [E01 story 1](../../epic-gw-r1-console-shell/tickets/story-open-console-through-bff-and-see-gateway-health.md) (health API and app frame), [E01 story 2](../../epic-gw-r1-console-shell/tickets/story-navigate-every-planned-page-under-system-mode-bar.md) (setup page route)

## Notes

- Decision: 2026-12-14 (Decision N3). Former S0 story 1 without its one-port skeleton, which moved to E01 story 1; the scheduler start on store-ready moved to E05.
- Decision: 2026-12-14 (source: design 08 Setup wizard). The store status and the "switch the system store" offer live on the setup page `/setup`, not on a separate System page card; the offer opens the wizard of story 3.
- Decision: 2026-12-14 (Decision N4). SQLite runs in-process in a temp directory, so it is the default test store; other providers are mocked.
- Decision: 2026-12-14 (user, UX basis). Screens and states come from 08 and beehexa.design (INV-24); no `DESIGN.md` or `EXPERIENCE.md`.
- Risk: medium — every later slice keeps its data in this store, so a wrong migration or lock rule stops the gateway for every operator.
