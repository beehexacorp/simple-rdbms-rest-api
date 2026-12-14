---
id: 5
type: story
title: "Verify flagged system store providers"
parent: epic-gw-r7-mcp-and-remaining
covers: ["REQ-05"]
okrs: []
invariants: ["INV-19", "INV-26"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md"]
after: [1, "2.1", "4.2", "5.3", "5.6"]
refined: true
hitl: false
risk: medium
---

# Verify flagged system store providers

## Description

The Firebird, MySQL and MariaDB system store providers get every store migration, proven by reviewed golden DDL in CI, so that each provider can lose its experimental flag once its real-database claim is confirmed. There is no Oracle store provider while Oracle is ignored (Decision O1).

## Requirements

- **REQ-05 — Migrations per provider:** The gateway build shall include `R2_SystemStore` through `R7_Mcp` in the Firebird and MySQL store migrations assemblies.
- **REQ-05 — Golden DDL:** WHEN the CI build generates a flagged provider's migration script, the golden test shall find it equal to the reviewed golden script.
- **REQ-05 — MariaDB scripts:** The gateway build shall generate `mariadb` store scripts that equal the `mysql` scripts byte for byte.
- **REQ-05 — Active-run index (Decision M):** The Firebird and MySQL store scripts shall enforce one active analyze run per connection with the 00 index form.
- **REQ-05 — No wrong index:** IF a store script holds a unique index on `connection_id` alone or over `status IN (…)`, THEN the golden test shall fail.
- **REQ-05 — Identifiers:** IF a generated store identifier is longer than 30 characters, THEN the golden test shall fail and name the identifier.
- **REQ-05 — Experimental listing:** WHEN an operator lists store providers, the gateway shall mark each unverified provider `experimental: true`.
- **REQ-05 — Experimental refusal:** IF an operator selects an unverified provider without `RDBMS_STORE_EXPERIMENTAL=true`, THEN the gateway shall answer 400 `provider-experimental`.
- **REQ-05 — Verified after claims:** The gateway shall mark a flagged provider verified only through a reviewed code change made after its real-database claim is confirmed.
- **REQ-05 — Oracle:** The gateway shall offer no `oracle` store provider while Oracle is ignored (Decision O1).
- **REQ-05 — MariaDB under mysql:** IF the provider is `mysql` and `SELECT VERSION()` names MariaDB, THEN the gateway shall answer 422 `store-test-failed`.
- **REQ-05 — MySQL under mariadb:** IF the provider is `mariadb` and `SELECT VERSION()` does not name MariaDB, THEN the gateway shall answer 422 `store-test-failed`.
- **REQ-05 — Real-DB pre-check:** IF `rdbms_*` or `__EFMigrations*` objects already exist in the target, THEN the real-database store test shall fail before migrating.
- **REQ-05 — Default command (INV-26):** The default test command shall skip the real-database store test classes.
- **REQ-05 — Connection details (INV-19):** The real-database store tests shall read connection details only from environment variables, never from tracked files.
- **REQ-05 — No details in output (INV-19):** The real-database store tests shall not write connection details to test output or logs.

The index forms, the golden root and the environment variable names are in [00 flagged store providers](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#flagged-store-providers-r7). The designated real-database runs are claims AC5-8 (Firebird) and AC5-9 (MySQL, MariaDB) in the [Real-DB claims list](spike-real-db-verification.md).

## Invariants & Boundaries

- Binding invariants: INV-19 (no secret exposure), INV-26 (spec-first tests)
- Must not change: the migrations of the verified providers (SQLite, PostgreSQL, SQL Server).
- Out of scope: the Oracle store provider (Decision O1); data migration between store providers (E02 store switch); running any real-database test (the claims list owns the designated runs).

## Verification

Every case runs in CI without any database.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC5-1 (Migrations per provider, Golden DDL) | Firebird migrations assembly; generate each of the five migrations | Each equals its Firebird golden script | Golden test |
| AC5-2 (Golden DDL, MariaDB scripts) | MySQL migrations assembly; generate each migration for `mysql` and `mariadb` | Each equals its MySQL golden script; the `mariadb` scripts equal the `mysql` scripts byte for byte | Golden test |
| AC5-3 (Active-run index, No wrong index) | All Firebird and MySQL scripts; scan for the one-active-run index | Firebird: exactly one unique `COMPUTED BY (CASE WHEN status IN ('pending','running') THEN connection_id END)` index; MySQL: the virtual column `active_conn_id` and one unique index on it; no unique index on `connection_id` alone or over `status IN (…)` | Golden test |
| AC5-4 (Identifiers) | Every generated script of every store migrations assembly (SQLite, PostgreSQL, SQL Server, Firebird, MySQL) | All identifiers ≤ 30 characters; the test names any offender | Golden test |
| AC5-5 (Experimental listing, Experimental refusal, Verified after claims, Oracle) | Catalog with `firebird` verified and `mysql`, `mariadb` not; `GET /api/v1/system/store`; select `mysql` without `RDBMS_STORE_EXPERIMENTAL`; select `firebird` without it | `experimental` false for `firebird` and true for the others, and no `oracle` entry; 400 `provider-experimental`; accepted | Unit test (test catalog) |
| AC5-6 (MariaDB under mysql, MySQL under mariadb) | Mocked store connection whose `SELECT VERSION()` returns `10.11.6-MariaDB` under `mysql`; `8.4.3` under `mariadb` | 422 `store-test-failed` with the MariaDB message; 422 with the reverse message | Unit test |
| AC5-7 (Real-DB pre-check) | Fake catalog reader that returns an existing `rdbms_settings` table; start a real-database store test class | The test fails before migrating and lists `rdbms_settings`; nothing is created | Unit test |
| AC5-10 (Default command, Connection details, No details in output; INV-26, INV-19) | Default test command with no real-database environment variable set; scan of tracked files and test output | The real-database store classes are skipped; no connection string appears in tracked files or output | CI test run and repository scan |

Verify: In CI without any database, the generated Firebird, MySQL and MariaDB store DDL equals the reviewed golden scripts, and the catalog, family-check and real-database pre-check tests pass.

## References

- parent — [epic-gw-r7-mcp-and-remaining](../epic-gw-r7-mcp-and-remaining.md), section Requirements
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#flagged-store-providers-r7), sections Provider and migration strategy, Flagged store providers, Migration locks
- research — [ef-store-probe-r6-1.md](../../../../research-data-gateway/digests/ef-store-probe-r6-1.md) (E2–E8)
- spike — [Real-DB claims list](spike-real-db-verification.md), claims AC5-8 and AC5-9

## Notes

- Decision: 2026-12-14 (Decision N3). Former S7 story 4.
- Decision: 2026-12-14 (Decisions N4 and O2). The Verify line is CI-only; the designated real-database runs (former acceptance rows AC5-8 and AC5-9) are claims AC5-8 and AC5-9 of the Real-DB claims list and never block this story.
- Decision: 2026-12-14 (Decision O1). Oracle is ignored for now; there is no Oracle store provider, as the [epic](../epic-gw-r7-mcp-and-remaining.md) lists it as a non-goal (corrected 2026-12-14; it was a flagged, unverified provider).
- Decision: 2026-12-14 (source: 00 Flagged store providers, "the verified set in one code table, `StoreProviderCatalog`"). Marking a provider verified is a reviewed code change, not a runtime switch.
- Decision: 2026-12-14 (source: ef-store-probe-r6-1, E2–E8). MySQL drops `HasFilter` (E2); Firebird 13.0.0 mis-generates `HasFilter` and drops computed columns (E3, E4); generated column forms (E5); lock release per provider (E7, E8).
- Decision: 2026-12-14 (sequencing). Prerequisites: story 1 (`R7_Mcp`), "2.1" (`R2_SystemStore`), "4.2" (`R3_Connections`), "5.3" (`R4_SchemaCatalog`), "5.6" (`R4_BackgroundJobs`), because the golden DDL includes every one of these migrations.
- Assumption: the index name is `ix_analyze_runs_active` (22 characters) in the Firebird and MySQL goldens; the verified providers keep the name their `R4_SchemaCatalog` migration uses.
- Assumption: a unique index allows several NULL keys on MySQL, MariaDB and Firebird, so finished runs never collide; claims AC5-8 and AC5-9 confirm it.
- Risk: medium — a wrong golden script lets a flagged provider break its store migrations once its flag is lifted.
