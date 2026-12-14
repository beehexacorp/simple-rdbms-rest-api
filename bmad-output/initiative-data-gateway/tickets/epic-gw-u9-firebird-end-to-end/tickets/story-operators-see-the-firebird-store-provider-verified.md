---
id: 5
type: story
title: "Operators see the Firebird store provider verified before its experimental flag is removed"
parent: epic-gw-u9-firebird-end-to-end
covers: ["E09-REQ-20"]
okrs: []
invariants: ["INV-19", "INV-26"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md"]
after: ["18.1", "18.3", "19.5", "20.1", "24.1"]
refined: true
hitl: false
risk: medium
---

# Operators see the Firebird store provider verified before its experimental flag is removed

## Description

An operator who chooses a system store in the setup wizard sees the Firebird card marked experimental until the Firebird store provider is verified. The Firebird store migrations assembly gets every release-1 store migration, proven by reviewed golden DDL in CI, and the flag is removed only after its real-database claim is confirmed. The `mysql` and `mariadb` store providers are on the roadmap with their dialect packs (Decision Z3), and there is no Oracle store provider.

## Requirements

- **E09-REQ-20 — Migrations:** The gateway build shall include the release-1 migrations `R2_SystemStore` through `R4_BackgroundJobs` in the Firebird store migrations assembly.
- **E09-REQ-20 — Golden DDL:** WHEN the CI build generates a Firebird store migration script, the golden test shall find it equal to the reviewed golden script.
- **E09-REQ-20 — Last migration:** The Firebird golden set shall end at `R4_BackgroundJobs`, because the `R7_Mcp` migration is on the roadmap (Decision Z2).
- **E09-REQ-20 — Active-run index (Decision M):** The Firebird store scripts shall enforce one active analyze run per connection with the 00 `COMPUTED BY` index form.
- **E09-REQ-20 — No wrong index:** IF a Firebird store script holds a unique index on `connection_id` alone or over `status IN (…)`, THEN the golden test shall fail.
- **E09-REQ-20 — Identifiers:** IF a generated store identifier is longer than 30 characters, THEN the golden test shall fail and name the identifier.
- **E09-REQ-20 — Experimental listing:** WHEN an operator lists store providers, the gateway shall mark `firebird` `experimental: true` while it is unverified.
- **E09-REQ-20 — Experimental refusal:** IF an operator selects the unverified `firebird` provider without `RDBMS_STORE_EXPERIMENTAL=true`, THEN the gateway shall answer 400 `provider-experimental`.
- **E09-REQ-20 — Wizard card:** WHILE `firebird` is unverified, the setup wizard shall mark its Firebird card `experimental` and disable it unless health reports the experimental flag.
- **E09-REQ-20 — Verified after claims:** The gateway shall mark `firebird` verified only through a reviewed code change made after claim AC5-8 is confirmed.
- **E09-REQ-20 — Release-1 providers:** The gateway shall list no `mysql`, `mariadb` or `oracle` store provider in release 1 (Decisions O1 and Z3).
- **E09-REQ-20 — Real-DB pre-check:** IF `rdbms_*` or `__EFMigrations*` objects already exist in the target, THEN the real-database store test shall fail before migrating.
- **E09-REQ-20 — Default command (INV-26):** The default test command shall skip the real-database store test classes.
- **E09-REQ-20 — Connection details (INV-19):** The real-database store tests shall read connection details only from environment variables, never from tracked files.
- **E09-REQ-20 — No details in output (INV-19):** The real-database store tests shall not write connection details to test output or logs.

The index form, the golden root and the environment variable name `RDBMS_REALDB_FIREBIRD_STORE` are in [00 flagged store providers](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#flagged-store-providers-r7); the wizard card is in [08 setup wizard](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#setup-wizard). The designated real-database run is claim AC5-8 in the [Real-DB claims list](spike-real-db-verification.md).

## Invariants & Boundaries

- Binding invariants: INV-19 (no secret exposure), INV-26 (spec-first tests)
- Must not change: the migrations of the verified providers (SQLite, PostgreSQL, SQL Server); the setup wizard and store switch of [story 18.3](../../epic-gw-u2-system-store-and-settings/tickets/story-switch-system-store.md), apart from the Firebird card state.
- Out of scope: the `mysql` and `mariadb` store providers, their golden DDL and their family check (roadmap, Decision Z3); the Oracle store provider (Decisions O1 and Z3); the roadmap migration `R7_Mcp` (Decision Z2); data migration between store providers (story 18.3); running any real-database test (story 25.6 owns the designated runs).

## Verification

Every case runs in CI without any database. AC5-11 runs the console through the BFF against a gateway on a temporary SQLite store.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC5-1 (Migrations, Golden DDL, Last migration) | Firebird migrations assembly; generate each release-1 migration `R2_SystemStore`, `R3_Connections`, `R4_SchemaCatalog`, `R4_BackgroundJobs` | Each equals its Firebird golden script; the golden set holds no `R7_Mcp` script | Golden test |
| AC5-3 (Active-run index, No wrong index) | All Firebird scripts; scan for the one-active-run index | Exactly one unique `COMPUTED BY (CASE WHEN status IN ('pending','running') THEN connection_id END)` index; no unique index on `connection_id` alone or over `status IN (…)` | Golden test |
| AC5-4 (Identifiers) | Every generated script of every release-1 store migrations assembly (SQLite, PostgreSQL, SQL Server, Firebird) | All identifiers ≤ 30 characters; the test names any offender | Golden test |
| AC5-5 (Experimental listing, Experimental refusal, Verified after claims, Release-1 providers) | Release-1 `StoreProviderCatalog` with `firebird` unverified; `GET /api/v1/system/store`; select `firebird` without `RDBMS_STORE_EXPERIMENTAL`, then with it set to `true`; then a test catalog with `firebird` verified | `sqlite`, `postgres`, `sqlserver` with `experimental` false and `firebird` with `experimental` true; no `mysql`, `mariadb` or `oracle` entry; 400 `provider-experimental`, then accepted; with the test catalog, `firebird` `experimental` false | Unit test (test catalog) |
| AC5-7 (Real-DB pre-check) | Fake catalog reader that returns an existing `rdbms_settings` table; start the Firebird real-database store test class | The test fails before migrating and lists `rdbms_settings`; nothing is created | Unit test |
| AC5-10 (Default command, Connection details, No details in output; INV-26, INV-19) | Default test command with `RDBMS_REALDB_FIREBIRD_STORE` unset; scan of tracked files and test output | The real-database store class is skipped; no connection string appears in tracked files or output | CI test run and repository scan |
| AC5-11 (Wizard card) | Console through the BFF; release-1 catalog with `firebird` unverified; health without the experimental flag, then a gateway started with `RDBMS_STORE_EXPERIMENTAL=true` | Open Setup and the wizard step 1 **Choose**: radio cards SQLite, PostgreSQL and SQL Server, and a Firebird card marked `experimental` and disabled; no MySQL, MariaDB or Oracle card. With the flag, the Firebird card is enabled and still marked `experimental` | Console (Playwright) |

Verify: In the setup wizard, the Firebird store card shows `experimental` and stays disabled unless health reports the experimental flag, and no MySQL, MariaDB or Oracle card shows; in CI without any database, the four release-1 Firebird store migration scripts equal their reviewed goldens, and the catalog and real-database pre-check tests pass.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/epic-gw-u9-firebird-end-to-end.md
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#flagged-store-providers-r7), sections Provider and migration strategy, Flagged store providers, Migration locks, Data model (migrations per slice)
- design — [08 setup wizard](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#setup-wizard), step 1 Choose
- research — [ef-store-probe-r6-1.md](../../../../research-data-gateway/digests/ef-store-probe-r6-1.md) (E3, E4, E7, E8)
- story — [story 18.3, Configure the system store from the setup wizard](../../epic-gw-u2-system-store-and-settings/tickets/story-switch-system-store.md)
- spike — [Real-DB claims list](spike-real-db-verification.md), claim AC5-8

## Notes

- Decision: 2026-12-14 (Decision N3). Former S7 story 4, then old E08 story 5.
- Decision: 2026-12-14 (Decisions Z2–Z5 re-cut). Only the Firebird part stays in release 1, in slice U9. The `mysql` and `mariadb` parts (former AC5-2, AC5-6 and the family check) and their real-database claim AC5-9 are roadmap and return with the MySQL and MariaDB packs; their case ids are not reused. The golden DDL ends at `R4_BackgroundJobs`, the last release-1 migration, because `R7_Mcp` is roadmap ([00 flagged store providers](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#flagged-store-providers-r7)).
- Decision: 2026-12-14 (Decision Z4). The story is visible on its own, because the setup wizard of story 18.3 exists: AC5-11 is its console check, and the wizard's Firebird card stays marked experimental until AC5-8 is confirmed.
- Decision: 2026-12-14 (Decisions N4 and O2). The CI cases need no database; the designated real-database run (former acceptance row AC5-8) is claim AC5-8 of the Real-DB claims list and never blocks this story.
- Decision: 2026-12-14 (Decisions O1 and Z3). Oracle is set aside; there is no Oracle store provider (corrected 2026-12-14; it was once a flagged, unverified provider).
- Decision: 2026-12-14 (source: 00 Flagged store providers, "the verified set in one code table, `StoreProviderCatalog`"). Marking a provider verified is a reviewed code change, not a runtime switch.
- Decision: 2026-12-14 (source: ef-store-probe-r6-1, E3, E4, E7, E8). Firebird provider 13.0.0 mis-generates `HasFilter` and drops computed columns (E3, E4), so the one-active-run index is raw SQL; lock release per provider (E7, E8).
- Decision: 2026-12-14 (sequencing). The golden DDL includes every release-1 migration, so the entry waits on 18.1 (`R2_SystemStore`), 19.5 (`R3_Connections`), 20.1 (`R4_SchemaCatalog`) and 24.1 (`R4_BackgroundJobs`), and on 18.3 for the wizard card.
- Assumption: the index name is `ix_analyze_runs_active` (22 characters) in the Firebird goldens; the verified providers keep the name their `R4_SchemaCatalog` migration uses.
- Assumption: a Firebird unique index allows several NULL keys, so finished runs never collide; claim AC5-8 confirms it.
- Risk: medium — a wrong golden script lets the Firebird store provider break its store migrations once its flag is lifted.
