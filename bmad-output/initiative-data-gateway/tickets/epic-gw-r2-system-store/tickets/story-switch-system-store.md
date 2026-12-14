---
id: 3
type: story
title: "Configure the system store from the setup wizard"
parent: "epic-gw-r2-system-store"
covers: ["REQ-04"]
okrs: []
invariants: ["INV-19", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/09-structure-fsd-ddd.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [1, 2]
refined: true
hitl: false
risk: medium
---

# Configure the system store from the setup wizard

## Description

An operator who does not want SQLite moves the gateway to PostgreSQL or SQL Server from the console setup wizard: test, save (the candidate is migrated) and restart onto it. The switch applies only after a restart and can be rolled back by hand.

## Requirements

- **REQ-04 — Test store:** WHEN an operator posts a candidate to `POST /api/v1/system/store/test`, the gateway shall connect and return the provider version.
- **REQ-04 — Test failure:** IF the candidate cannot be reached or opened, THEN the gateway shall return 422 `store-test-failed` with a safe message.
- **REQ-04 — Migrate candidate:** WHEN an operator saves a store with `PUT /api/v1/system/store`, the gateway shall apply every shipped migration and seed to the candidate.
- **REQ-04 — Keep previous:** WHEN the candidate migration succeeds, the gateway shall copy the current `{dataDir}/system.env` to `system.env.prev`.
- **REQ-04 — Write system.env:** WHEN the candidate migration succeeds, the gateway shall write `system.env` with the connection encrypted under the `store-connection` purpose.
- **REQ-04 — Save response:** WHEN the save succeeds, the gateway shall return `migrated: true` and `restartRequired: true`.
- **REQ-04 — Migration failure:** IF the candidate migration fails, THEN the gateway shall return 422 `store-migration-failed`.
- **REQ-04 — File unchanged:** IF the candidate migration fails, THEN the gateway shall leave `system.env` unchanged.
- **REQ-04 — Restart only:** WHILE the gateway has not restarted after a save, the gateway shall keep serving on the previous store.
- **REQ-04 — Use after restart:** WHEN the gateway restarts after a save, the gateway shall open the saved store and report `store.source = system.env`.
- **REQ-04 — Env precedence:** IF a process environment variable also sets the store, THEN the gateway shall return `overriddenByProcessEnv: true` on save.
- **REQ-04 — Env warning:** WHEN the save response carries `overriddenByProcessEnv: true`, the wizard shall warn that the environment variable wins.
- **REQ-04 — Unreachable after restart:** IF the saved store is unreachable at the next boot, THEN the gateway shall keep retrying without falling back to the previous store.
- **REQ-04 — Manual rollback:** WHEN an operator restores `system.env.prev` and restarts, the gateway shall open the previous store.
- **REQ-04 — Redaction:** The gateway shall return every store connection string with its password replaced by `***`.
- **REQ-04 — Verified providers:** The setup wizard shall offer SQLite, PostgreSQL and SQL Server as verified store providers.
- **REQ-04 — Flagged providers:** IF an operator selects a flagged provider without `RDBMS_STORE_EXPERIMENTAL=true`, THEN the gateway shall return 400 `provider-experimental`.
- **REQ-04 — Wizard steps:** WHEN the operator chooses to switch the system store, the console shall run the steps choose, fields, test, save and restart.
- **REQ-04 — Step states:** The wizard shall show each step state with an icon and a text label.
- **REQ-04 — Test retry:** IF the wizard's test step fails, THEN the wizard shall return to the fields step without saving.
- **REQ-04 — Restart step:** The wizard restart step shall state that the switch applies only after a restart.
- **REQ-04 — Rollback guidance:** IF the new store stays unreachable after the restart, THEN the setup page shall show the manual rollback steps.

## Invariants & Boundaries

- Binding invariants: INV-19 (no secret exposure), INV-27 (real-database tests)
- Must not change: the zero-config start (story 1) and the startup order and canary rules (story 2).
- Out of scope: data copy between stores; verification of the flagged providers (E08 story 5); the scheduler start on the new store (E05).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-04 test store, test failure | Test with a mocked provider factory that opens, then throws | 200 with the version; then 422 `store-test-failed` with a safe message | Unit + API test |
| REQ-04 migrate candidate, keep previous, write system.env, save response | Save a second SQLite file as the candidate | 200 `migrated: true`, `restartRequired: true`; the candidate has the `R2_SystemStore` tables and seeds; `system.env.prev` holds the old content; `system.env` holds an `enc:v1:` value | Integration test (SQLite) |
| REQ-04 restart only | Health right after the save | Still the first store | Integration test (SQLite) |
| REQ-04 use after restart | Restart after the save | Health shows `source=system.env` and the candidate path | Integration test (SQLite) |
| REQ-04 migration failure, file unchanged | Candidate is a read-only SQLite file | 422 `store-migration-failed`; `system.env` byte-identical | Integration test |
| REQ-04 env precedence, env warning | `RDBMS_STORE_PROVIDER` also set, then save | `overriddenByProcessEnv: true`; the wizard shows the warning | API test + Playwright |
| REQ-04 unreachable after restart, manual rollback | Saved store unreachable at boot (mocked) | Gateway up, setup routes 200, store routes 503 `store-unavailable`, retries logged, no fallback; restore `system.env.prev` and restart → previous store back | Integration test |
| REQ-04 redaction, INV-19 | `GET /api/v1/system/store` after a save with a password; logs of the save | Password shown as `***`; no password in logs | API test + log assertion |
| REQ-04 verified providers, flagged providers | Wizard step 1; `PUT /system/store` with `provider=mysql`, no flag | SQLite, PostgreSQL and SQL Server enabled, flagged ones marked experimental; API returns 400 `provider-experimental` | Playwright + API test |
| REQ-04 wizard steps, step states, test retry, restart step | Wizard against a stub gateway; test fails, then passes | Five steps with icon and text states; failed test returns to fields; restart step says the switch applies after restart | Playwright |
| REQ-04 rollback guidance | Stub health reports the new store unavailable after restart | Setup page shows the manual rollback steps | Playwright |
| INV-27 | Claim R7-PGS-1: designated real-DB test (opt-in `[Trait("Category","RealDb")]`), only on a DevOps-provided PostgreSQL 19 store the user designates: test, save, restart | Health `provider=postgres`; every object the test created is removed afterwards, confirmed by a catalog query, and the removal is reported | Real-DB test (opt-in) |

Verify: In the console, run the wizard with a second SQLite file: the test succeeds, save reports the candidate migrated and restart required while health still shows the old store; after a restart health shows source system.env; restoring `system.env.prev` and restarting returns to the previous store.

## References

- parent — [epic-gw-r2-system-store.md](../epic-gw-r2-system-store.md), section Requirements
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#store-switch-sequence), sections Store switch sequence, Flagged store providers, Setup API, Setup wizard UX, Backup and moving to another machine
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#setup-wizard), section Setup wizard
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1), sections Control plane (GetStore, TestStore, SaveStore, Restart), Error-code registry
- related — [E08 story 5](../../epic-gw-r7-mcp-and-remaining/tickets/story-verify-flagged-store-providers.md) removes the flag for Firebird, MySQL and MariaDB
- related — [Real-DB claims list](../../epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md)

## Notes

- Decision: 2026-12-14 (Decision N3). Former S0 story 3 plus the setup wizard from former S0 story 6.
- Decision: 2026-12-14 (validation report R2). This story waits on story 2: it encrypts `system.env` under the key ring's `store-connection` purpose, and both change the startup sequence.
- Decision: 2026-12-14 (Decision O1; design 00 Provider and migration strategy). Flagged providers are MySQL, MariaDB, Firebird and Oracle; E08 story 5 verifies Firebird, MySQL and MariaDB, and Oracle stays flagged (Decision O1).
- Decision: 2026-12-14 (Decision P3, user). PostgreSQL 19 is the first target of the designated store test; 18 and 12 remain supported.
- Decision: 2026-12-14 (Decisions N4 and O2). Default tests use SQLite files and mocked providers; the real-DB row runs only on a DevOps-provided environment and is on the Real-DB claims list.
- Decision: 2026-12-14 (user, UX basis). Screens and states come from 08 and beehexa.design (INV-24); no `DESIGN.md` or `EXPERIENCE.md`.
- Risk: medium — a wrong switch leaves the gateway on an empty or unreachable store until the operator rolls back by hand.
