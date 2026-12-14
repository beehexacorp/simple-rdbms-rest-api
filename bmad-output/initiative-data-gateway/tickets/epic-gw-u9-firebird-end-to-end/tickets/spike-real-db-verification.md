---
id: 6
type: spike
title: "Real-DB claims list: which claims hold on DevOps-provided databases?"
parent: epic-gw-u9-firebird-end-to-end
covers: ["E09-REQ-21"]
okrs: []
invariants: ["INV-19", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md"]
after: []
refined: true
hitl: true
risk: low
---

# Real-DB claims list: which claims hold on DevOps-provided databases?

## Description

Question: which claims that the specification, the golden SQL and the mocked-driver tests accept also hold on a real database? This file is the single register of those claims for release 1 (35 claims, in plan order PostgreSQL then Firebird, plus the release-1 store providers SQLite, PostgreSQL, SQL Server and Firebird; Decision Z3) and the record of every designated run. The claims of the roadmap dialect packs and store providers are [kept aside for the roadmap](#kept-aside-for-the-roadmap).

Nobody waits on it: every claim is non-blocking (Decisions N5 and O2), and no story's acceptance depends on a run. People do part of the work: DevOps prepares each database, and the user provides the connection details, designates the claims and signs off each run. Answers go to the [run log](#run-log) and the claim rows of this file; a refuted claim opens a bug against its source story. Each row keeps the ID of its source story or dialect design; a row whose source has no ID gets a register ID that starts with `R7-` (the former slice name, kept as a stable prefix).

## Approach

1. The user names a DevOps-provided environment and the claim IDs to run; no other claim runs.
2. The agent checks that each designated claim's source story is done first; otherwise that claim waits.
3. The agent never installs, downloads, starts or administers a database, container or VM, and never changes server settings.
4. The agent reads connection details from environment variables only; they never enter tracked files, test output or logs.
5. The agent runs each designated claim as an opt-in `RealDb` test; the default test command excludes that category.
6. After each run, the test removes everything it created: rows, tables, views, types, sequences, schemas, users and roles.
7. The agent runs the claim's cleanup evidence query and records its result, which must be 0.
8. The agent writes the run report, appends a run log row and opens a bug for each refuted claim.
9. The user, who owns the sign-off, reviews the report and signs off the run.
10. Time box: one designated run per environment; exit when each designated claim is confirmed, refuted or reported as not run.

## Acceptance Criteria

1. **Complete register:** Every release-1 claim that awaits a real database appears once, with its source, engine and version, created objects, cleanup and evidence query.
   Verify: [Claim counts](#claim-counts) shows 35 release-1 claims, and plan review maps each real-database row of a release-1 story or of the PostgreSQL and Firebird dialect designs to one row of this file.
2. **Designated run:** Each claim that the user designates runs as an opt-in `RealDb` test on the named DevOps environment, after its source story is done.
   Verify: the [run log](#run-log) row names the environment, the designation message, the claim IDs and the `dotnet test --filter "Category=RealDb&…"` command.
3. **Cleanup proven:** After each run, the test has removed everything it created, and the claim's evidence query returns 0.
   Verify: the run report quotes the evidence query ID, its text and the result 0, or states None-reached or "no object created".
4. **Owner sign-off:** Each designated claim is recorded as confirmed or refuted, each refuted claim has a bug against its source story, and the user signs off the run.
   Verify: the run log row, the bug links and the user's sign-off message quoted in the run report.

## Rules for every claim (Decision O2)

These rules restate the HARD RULES of the repository's `AGENTS.md` and the [spine testing policy](../../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2) (INV-27, INV-19).

| Rule | Detail |
|---|---|
| No environment work by agents | Agents never install, download, start or administer a database server, container or VM, and never change server settings. |
| DevOps provides the environment | DevOps prepares each database, server setting and account that a row needs. The user hands over the connection details. |
| The user designates the run | A claim runs only when the user names it, or names a group of claims, for a provided environment. |
| Source story first | A claim runs only after its source story is done; until then it stays open. |
| Opt-in test category | Every claim is a test in `[Trait("Category","RealDb")]`; the `R7-CON-` console claims are Playwright tests tagged `@realdb`. The default test command excludes both, and CI never gates on them. |
| Mandatory cleanup | After each run, the test removes everything it created in that database: rows, tables, views, types, sequences, schemas, users and roles. The report names what was removed and the [evidence query](#cleanup-evidence-queries) result. A run is not complete until its cleanup is reported. |
| No credentials in tracked files | Connection details come from environment variables (for example `RDBMS_REALDB_FIREBIRD_STORE`). They never appear in tracked files, test output or logs (INV-19). |
| Never blocking | Every row is "No — non-blocking". A refuted claim opens a bug against the source story; it does not reopen the story's acceptance. |

```mermaid
flowchart LR
  D[DevOps prepares a database] --> U[User provides connection details and designates claims]
  U --> S{Source story done?}
  S -->|no| W[Claim waits]
  S -->|yes| T[Agent runs the designated RealDb tests]
  T --> C[Test drops everything it created]
  C --> Q[Evidence query returns 0]
  Q --> R[Run report: per claim confirmed or refuted]
  R -->|refuted| B[Bug against the source story]
  R --> O[User signs off; run log row added]
```

## Cleanup evidence queries

Each release-1 row names one of these queries; the queries of the roadmap claims are [kept aside](#roadmap-cleanup-evidence-queries). The run report quotes the query and its result, which must be 0.

| Query ID | Engine | Query (expected result 0) | Proves |
|---|---|---|---|
| Q-PG-NS | PostgreSQL | `SELECT COUNT(*) FROM pg_namespace WHERE nspname LIKE 'gwtest\_%'` | No `gwtest_` schema remains (`DROP SCHEMA … CASCADE` removed its types, tables and views) |
| Q-PG-STORE | PostgreSQL | `SELECT COUNT(*) FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace WHERE n.nspname = current_schema() AND (c.relname LIKE 'rdbms\_%' OR c.relname LIKE '\_\_EFMigrations%')` | No system store relation, index or sequence remains |
| Q-FB-REL | Firebird | `SELECT COUNT(*) FROM RDB$RELATIONS WHERE RDB$RELATION_NAME STARTING WITH 'GWT_'` | No `GWT_` table or view remains (indexes, constraints and rows go with the table) |
| Q-FB-GEN | Firebird | `SELECT COUNT(*) FROM RDB$GENERATORS WHERE RDB$GENERATOR_NAME STARTING WITH 'GWT_'` | No `GWT_` sequence remains |
| Q-FB-USR | Firebird | `SELECT COUNT(*) FROM SEC$USERS WHERE SEC$USER_NAME STARTING WITH 'GWT_'` | No test user remains |
| Q-FB-STORE | Firebird | `SELECT COUNT(*) FROM RDB$RELATIONS WHERE RDB$SYSTEM_FLAG = 0 AND (UPPER(RDB$RELATION_NAME) STARTING WITH 'RDBMS_' OR UPPER(RDB$RELATION_NAME) STARTING WITH '__EFMIGRATIONS')` | No system store table or EF history or lock table remains |
| Q-SS-STORE | SQL Server | `SELECT COUNT(*) FROM sys.objects WHERE is_ms_shipped = 0 AND (name LIKE 'rdbms[_]%' OR name LIKE '[_][_]EFMigrations%')` | No system store table remains |
| None-reached | Any | No query: the attempt never reaches a database | The report states that the connection failed before any object could be created |

A connection-only claim creates nothing. Its report still runs the engine's evidence query and states "no object created".

## 1 — PostgreSQL

PostgreSQL is the reference dialect of release 1 and comes first in plan order (Decision Z3). PostgreSQL 19 is the first acceptance target (user decision 2026-12-14). Claims also run on 18, and on 12 where a row says so, when DevOps provides those servers. The dialect stories name 19 first as well. The four dialect rows and the console row have no source ID, so they carry register IDs.

| Claim ID | Claim | Source story | Engine/version needed | What the test creates | Cleanup + evidence query | Blocks anything? |
|---|---|---|---|---|---|---|
| R7-PG-1 | Good string → 200; wrong password → `connect-auth-failed`; missing database → `connect-database-not-found`; the `SHOW server_version` text parses | [19.4 Developers test a PostgreSQL connection string from the Connect sheet](../../epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-postgresql-connection-string-from-the-connect-sheet.md) (E03-REQ-06 real-DB row) | 19 first, then 18 and 12 when provided | Nothing | Q-PG-NS | No — non-blocking |
| R7-PG-2 | `RawCatalog` matches the fixture except schema names and `IsDefaultSchema`; the partition is absent and its parent present; the fingerprint is equal on both runs and on a database with an ICU default collation (collation `"C"`); `row_estimate` is NULL on 14+ before `ANALYZE` | [20.2 Developers analyze a PostgreSQL database and see its schema](../../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-postgresql-database-and-see-its-schema.md) (E04-REQ-04 real-DB row) | 19 first, then 18 (virtual generated column) and 12 when provided; one database with an ICU default collation | Schemas `gwtest_<run>` and `gwtest_<run>_archive` with enum, domain, identity, stored generated column and a partitioned table with one partition. `citext` is used only if it already exists; it is never installed | `DROP SCHEMA … CASCADE` on both; Q-PG-NS | No — non-blocking |
| R7-PG-3 | Three pages without duplicates or gaps for both seek forms; `LIKE` matches literal `%` and `_` with `standard_conforming_strings` on and off; the enum filter binds; a `timestamptz` written at +07:00 reads back as the same instant; `numeric(38,10)` `12345678901234567890.1234567890` reads exactly (`numeric(p>28)` read path); `EXPLAIN` shows an index condition on `("created_at", "id")` | [21.7 Read SQL for PostgreSQL](../../epic-gw-u5-preview-postgresql-sql/tickets/story-read-sql-postgresql.md) (E05-REQ-09) and [22.2 Execute PostgreSQL reads with the mocked driver](../../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-execute-postgresql-reads-with-the-mocked-driver.md) (E06-REQ-02 real-DB row) | 19 first, then 18 and 12 when provided | Schema `gwtest_<run>` with `orders` (120 rows) | `DROP SCHEMA gwtest_<run> CASCADE`; Q-PG-NS | No — non-blocking |
| R7-PG-4 | W1–W5 and W8 return rows as in the mocked runs (`DO UPDATE` returns the updated row; `DO NOTHING` plus read-back returns the existing row); 23505, 23503, 23502 and 23514 arrive as `PostgresException` and map to the E-goldens; a dropped column → `schema-drift`; a lock wait under a 1 s policy timeout → `statement-timeout`. The source row's `GENERATED ALWAYS` upsert → `428C9` expectation is superseded by RDB-PG-ID | [23.3 Write SQL and errors for PostgreSQL](../../epic-gw-u7-write-postgresql-rows/tickets/story-write-sql-postgresql.md) (E07-REQ-03 real-DB row) | 19 first, then 18 and 12 when provided | Schema `gwtest_<run>` with `orders` (identity BY DEFAULT, NOT NULL, CHECK, FK), `order_lines`, `customers_pk` and rows | Roll back the lock-holding session; `DROP SCHEMA gwtest_<run> CASCADE`; Q-PG-NS | No — non-blocking |
| RDB-PG-ID | Decision P3 on both identity kinds: an omitted key is generated; a supplied key is stored as given (`OVERRIDING SYSTEM VALUE` accepted on `GENERATED ALWAYS`, upsert included; W11 on the `BY DEFAULT` table, W12–W14 on the `GENERATED ALWAYS` table); a supplied value does not advance the identity sequence, so a later generated insert that reaches that value returns `unique-violation` (the accepted consequence; the reference does not state it) | [23.3 Write SQL and errors for PostgreSQL](../../epic-gw-u7-write-postgresql-rows/tickets/story-write-sql-postgresql.md) (E07-REQ-03 real-DB row) | 19 first, then 18 and 12 when provided | Schema `gwtest_<run>` with the R7-PG-4 tables plus a table whose PK is `GENERATED ALWAYS` identity, and rows | Same run as R7-PG-4; `DROP SCHEMA gwtest_<run> CASCADE`; Q-PG-NS | No — non-blocking |
| R7-CON-PG | In the console through the BFF, a developer connects a PostgreSQL connection, analyzes it, browses the SDL and `$metadata` tabs, pages a table in GraphQL and OData mode, and creates, updates, upserts and deletes a row through the playground | [23.6 Run mutations and OData writes from the playground](../../epic-gw-u7-write-postgresql-rows/tickets/story-run-mutations-and-odata-writes-from-the-playground.md) (the PostgreSQL console journey of slices U3–U7) | 19 first; 18 | Schema `gwtest_<run>` with `orders` and rows; the saved connection lives in the gateway's temporary SQLite store | `DROP SCHEMA gwtest_<run> CASCADE`; Q-PG-NS | No — non-blocking |

### 1b — PostgreSQL system store

These claims can share one designated run on one empty database or schema. The test refuses to start when Q-PG-STORE is not 0, as for [story 25.5](story-operators-see-the-firebird-store-provider-verified.md).

| Claim ID | Claim | Source story | Engine/version needed | What the test creates | Cleanup + evidence query | Blocks anything? |
|---|---|---|---|---|---|---|
| R7-PGS-1 | Switching the system store to PostgreSQL: test → save → restart → health reports `provider=postgres` | [18.3 Configure the system store from the setup wizard](../../epic-gw-u2-system-store-and-settings/tickets/story-switch-system-store.md) (E02-REQ-04 real-DB row) | 19 first; 18 (EF provider Npgsql 10.0.4) | All `rdbms_*` tables, `__EFMigrationsHistory` and copied rows. The gateway's bootstrap file goes in a temporary data directory, not in the database | Drop every created object and delete the temporary data directory; Q-PG-STORE | No — non-blocking |
| R7-PGS-2 | A gateway killed mid-migration releases the EF migration lock (`Transaction` release behavior), and the next start migrates without operator action | [00 migration locks](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#migration-locks-and-partial-ddl-recovery); [18.3 Configure the system store from the setup wizard](../../epic-gw-u2-system-store-and-settings/tickets/story-switch-system-store.md) | 19 first; 18 | Same objects as R7-PGS-1 | Same run as R7-PGS-1; Q-PG-STORE | No — non-blocking |
| R7-PGS-3 | The one-active-run unique index (Decision M) rejects a second active analyze run: two concurrent POSTs give one 202 and one 409 `analyze-already-running`; a finished run is accepted | [20.1 Developers analyze a connection from the Connect stepper](../../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md) (E04-REQ-01) | 19 first; 18 | Same objects as R7-PGS-1, plus test connection and analyze-run rows | Same run as R7-PGS-1; Q-PG-STORE | No — non-blocking |
| R7-PGS-4 | Connection search through `tsvector`: `q=kho` over 'Kho hàng' and 'ERP' returns only 'Kho hàng' | [19.8 Developers find connections by search, filter and cursor pages](../../epic-gw-u3-connect-to-postgresql/tickets/story-developers-find-connections-by-search-filter-and-cursor-pages.md) (E03-REQ-14) | 19 first; 18 | Same objects as R7-PGS-1, plus two test connection rows | Same run as R7-PGS-1; Q-PG-STORE | No — non-blocking |
| R7-PGS-5 | A fresh migration creates `rdbms_job_definitions` and `rdbms_job_runs`, and no table named `QRTZ_%` | [24.1 Operators see the background jobs run on schedule](../../epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-see-the-background-jobs-run-on-schedule.md) (E08-REQ-01) | 19 first; 18 | Same objects as R7-PGS-1 | Same run as R7-PGS-1; Q-PG-STORE | No — non-blocking |

## 2 — Firebird

Firebird is the second release-1 dialect, after PostgreSQL (Decision Z3). DevOps provides Firebird 3.0, 4.0 and 5.0 servers (5.0 is the first target; SQL Account databases run on 3.0), with FirebirdClient 10.3.4 on the test host. Design source: [Firebird real-database claims](../../../../arch-data-gateway/detail-design/dialects/firebird.md#real-database-claims).

| Claim ID | Claim | Source story | Engine/version needed | What the test creates | Cleanup + evidence query | Blocks anything? |
|---|---|---|---|---|---|---|
| RDB-C1 | `DetectSql` runs for a non-owner user (`MON$DATABASE` readable) and returns dialect 3 for an SQL Account database | [25.1 Connect to Firebird](story-connect-firebird.md) | 3.0, 4.0 and 5.0; an SQL Account database on 3.0 | Nothing; a `GWT_` user only if DevOps supplies no non-owner user | Drop the user if created; Q-FB-USR | No — non-blocking |
| RDB-C2 | Wrong password → 335544472 (or 335545106); wrong path → 335544344/335544734; closed port → 335544721; `WireCrypt=Required` against a `WireCrypt=Disabled` server → 335545064 | [25.1 Connect to Firebird](story-connect-firebird.md) | Any of 3.0, 4.0, 5.0; one server configured by DevOps with `WireCrypt=Disabled` | Nothing | None-reached (failed connections); Q-FB-USR after the run | No — non-blocking |
| RDB-C3 | With `Charset=NONE` on an SQL Account database, strings round-trip and non-UTF-8 bytes decode as U+FFFD | [25.1 Connect to Firebird](story-connect-firebird.md) | 3.0 SQL Account database | Nothing (reads existing rows) | Q-FB-REL | No — non-blocking |
| RDB-A1 | The catalog queries return the fixture (3.0 subset, 5.0 set); leading spaces of delimited names are kept | [25.2 Analyze Firebird](story-analyze-firebird.md) | 3.0 and 5.0 | `GWT_` fixture tables, views, indexes and constraints (analyze scope `GWT_*`) | Drop every created object; Q-FB-REL | No — non-blocking |
| RDB-A2 | `UniqueIndexes` runs on 3.0/4.0 (no `RDB$CONDITION_BLR`); `UniqueIndexesV5` excludes a partial unique index on 5.0 | [25.2 Analyze Firebird](story-analyze-firebird.md) | 3.0 or 4.0, and 5.0 | Same fixture as RDB-A1, plus a partial unique index on 5.0 | Same run as RDB-A1; Q-FB-REL | No — non-blocking |
| RDB-A3 | `CRYPT_HASH(row text USING SHA256)` on 5.0 equals the .NET SHA-256 of the same text read on 3.0; the fingerprint is stable across runs and changes after `ALTER TABLE GWT_ORDERS ADD X INTEGER` | [25.2 Analyze Firebird](story-analyze-firebird.md) | 3.0 and 5.0 | Same fixture as RDB-A1 | Same run as RDB-A1; Q-FB-REL | No — non-blocking |
| RDB-A4 | `ORDER BY` on `RDB$` names is binary (code-point) order | [25.2 Analyze Firebird](story-analyze-firebird.md) | 3.0 and 5.0 | Same fixture as RDB-A1 | Same run as RDB-A1; Q-FB-REL | No — non-blocking |
| RDB-R1 | Three pages through `FETCH FIRST` with the OR-expanded seek and `NULLS LAST`/`NULLS FIRST` return every row once | [25.3 Read SQL for Firebird](story-read-sql-firebird.md) | 3.0 and 5.0 | `GWT_ORDERS`, `GWT_TYPE_SAMPLES` and their rows | Drop both tables; Q-FB-REL | No — non-blocking |
| RDB-R2 | `LIKE @p ESCAPE '\'` matches literal `%` and `_`; a `contains` pattern longer than the column works or fails with 335544914 → `type-mismatch` (decides the open item) | [25.3 Read SQL for Firebird](story-read-sql-firebird.md) | 3.0 and 5.0 | Same tables as RDB-R1 | Same run as RDB-R1; Q-FB-REL | No — non-blocking |
| RDB-R3 | `INT128`, `DECIMAL(38,6)`, `DECFLOAT(34)`, `TIMESTAMP WITH TIME ZONE`, `BINARY(16)` and `BOOLEAN` bind and read as FRT-1 … FRT-5 | [25.3 Read SQL for Firebird](story-read-sql-firebird.md) | 5.0 | Same tables as RDB-R1 | Same run as RDB-R1; Q-FB-REL | No — non-blocking |
| RDB-R4 | A 500-value `IN` on `VARCHAR(255)` UTF8 is accepted (input-message size; `MaxParameters` 2,100) | [25.3 Read SQL for Firebird](story-read-sql-firebird.md) | 3.0 and 5.0 | Same tables as RDB-R1 | Same run as RDB-R1; Q-FB-REL | No — non-blocking |
| RDB-R5 | `CAST("C_DEC38" AS VARCHAR(40))` (the `ProjectColumn` cast) returns the exact digits of a `DECIMAL(38,6)` value outside the .NET `decimal` range; `STARTING WITH @p` matches the raw prefix, `%` included | [25.3 Read SQL for Firebird](story-read-sql-firebird.md) | 5.0 | Same tables as RDB-R1 (`GWT_TYPE_SAMPLES` holds `C_DEC38`) | Same run as RDB-R1; Q-FB-REL | No — non-blocking |
| RDB-W1 | `UPDATE`/`DELETE … RETURNING` that touch 3 rows return 3 rows through `ExecuteReaderAsync` | [25.4 Write SQL and errors for Firebird](story-write-sql-firebird.md) | 5.0 | `GWT_CUSTOMERS`, `GWT_ORDERS` (identity `BY DEFAULT`, FK, `CHECK (TOTAL >= 0)`), `GWT_ORDER_LINES` and rows | Drop the three tables; Q-FB-REL | No — non-blocking |
| RDB-W2 | `INSERT … RETURNING` and `UPDATE OR INSERT … RETURNING` return one row through `ExecuteReaderAsync`; `RecordsAffected` is 1 or −1 | [25.4 Write SQL and errors for Firebird](story-write-sql-firebird.md) | 3.0 | Same tables as RDB-W1 | Same run as RDB-W1; Q-FB-REL | No — non-blocking |
| RDB-W3 | `UPDATE OR INSERT … MATCHING ("ID")` takes the insert path, then the update path, with a `GENERATED BY DEFAULT` identity key | [25.4 Write SQL and errors for Firebird](story-write-sql-firebird.md) | 3.0, 4.0 and 5.0 | Same tables as RDB-W1 | Same run as RDB-W1; Q-FB-REL | No — non-blocking |
| RDB-W4 | Duplicate PK → 335544665; FK → 335544466; NOT NULL → 335544347 with `*** null ***`; CHECK → 335544558; dropped column → 335544578; dropped table → 335544580; a 4.0 statement timeout → 335545129 or `OperationCanceledException` | [25.4 Write SQL and errors for Firebird](story-write-sql-firebird.md) | 3.0, 4.0 (timeout) and 5.0 | Same tables as RDB-W1 | Same run as RDB-W1; Q-FB-REL | No — non-blocking |
| RDB-W5 | A lock conflict under the default `WAIT` transaction is cancelled by the token at 30 s (`op_cancel`) and returns `statement-timeout` | [25.4 Write SQL and errors for Firebird](story-write-sql-firebird.md) | 3.0 | Same tables as RDB-W1; a second session holds the row lock | Roll back both sessions, then drop the tables; Q-FB-REL | No — non-blocking |
| RDB-W6 | Decision P3 on 4.0 and 5.0 table `GWT_ALWAYS` (identity `GENERATED ALWAYS`): an insert without the key returns the generated key through `RETURNING`; an `INSERT … OVERRIDING SYSTEM VALUE` (FW15 shape) with a supplied key stores that key; the same insert without the clause is refused. It also checks whether `UPDATE OR INSERT … OVERRIDING SYSTEM VALUE … MATCHING` (FW17 shape) is accepted and stores the supplied key, which decides the Write story assumption (the 4.0 Language Reference shows `<override_opt>` only for `INSERT`). On 3.0 `GWT_ORDERS` (`BY DEFAULT`): an FW14-shaped insert stores the supplied key without any clause | [25.4 Write SQL and errors for Firebird](story-write-sql-firebird.md) | 3.0, 4.0 and 5.0 (`GWT_ALWAYS` on 4.0 and 5.0 only) | `GWT_ALWAYS` (identity `GENERATED ALWAYS`) on 4.0 and 5.0, plus the RDB-W1 tables, and rows | Drop `GWT_ALWAYS` and the RDB-W1 tables (rows included); Q-FB-REL | No — non-blocking |
| R7-FB-1 | A saved Firebird connection whose credentials the test revokes fails the background health check with `connect-auth-failed` within one interval | [24.3 Operators watch connection health on the Connections monitor](../../epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-watch-connection-health-on-the-connections-monitor.md) (E08-REQ-03 row) | Any Firebird version DevOps provides; an account allowed to manage users | User `GWT_HEALTH_<runId>` (then revoked); the saved connection lives in the gateway's temporary SQLite store, not in Firebird | Drop the user; Q-FB-USR | No — non-blocking |
| R7-CON-FB | In the console through the BFF, a developer connects a Firebird connection, analyzes it, browses the SDL and `$metadata` tabs, pages a table in GraphQL and OData mode, and creates, updates, upserts and deletes a row through the playground | [25.4 Write SQL and errors for Firebird](story-write-sql-firebird.md) (the Firebird console journey of stories 25.1–25.4) | 5.0 first; 3.0 when provided (an empty DevOps-provided database, never an SQL Account database) | `GWT_ORDERS` and rows; the saved connection lives in the gateway's temporary SQLite store, not in Firebird | Drop the table; Q-FB-REL | No — non-blocking |

### 2b — Firebird system store

| Claim ID | Claim | Source story | Engine/version needed | What the test creates | Cleanup + evidence query | Blocks anything? |
|---|---|---|---|---|---|---|
| AC5-8 | The store migrates to `R4_BackgroundJobs`, the last release-1 migration (`R7_Mcp` is roadmap); a second active run → SQLCODE -803 (GDS 335544665); a finished run and another connection's active run are accepted; a migration killed midway leaves a stale `__EFMigrationsLock` row that the next boot clears with `stale-migration-lock-cleared`, and the rerun succeeds | [25.5 Operators see the Firebird store provider verified before its experimental flag is removed](story-operators-see-the-firebird-store-provider-verified.md) | An empty Firebird 5.0 database (5.0 is the store target version); the run report records the build. The test refuses to start when Q-FB-STORE is not 0 | All `rdbms_*` tables, the raw `COMPUTED BY` index, `__EFMigrationsHistory`, `__EFMigrationsLock` and test rows | Drop every created object; Q-FB-STORE | No — non-blocking |

## 3 — SQL Server system store

SQL Server is a verified release-1 store provider; the SQL Server dialect packs are on the roadmap, so only these store claims are in release 1 (Decision Z3). The EF Core SQL Server provider supports SQL Server 2019 and later, so these claims never run on 2008–2017. They can share one designated run on one empty database. The test refuses to start when Q-SS-STORE is not 0.

| Claim ID | Claim | Source story | Engine/version needed | What the test creates | Cleanup + evidence query | Blocks anything? |
|---|---|---|---|---|---|---|
| R7-SSS-1 | A gateway killed mid-migration releases the EF lock (`sp_getapplock … @LockOwner='Session'`, `Connection` release behavior), and the next start migrates without operator action | [00 migration locks](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#migration-locks-and-partial-ddl-recovery) | 2019 or later (2022 or 2025) | All `rdbms_*` tables and `__EFMigrationsHistory` | Drop every created object; Q-SS-STORE | No — non-blocking |
| R7-SSS-2 | The one-active-run filtered unique index (Decision M) rejects a second active analyze run: one 202 and one 409 `analyze-already-running`; a finished run is accepted | [20.1 Developers analyze a connection from the Connect stepper](../../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md) (E04-REQ-01) | 2019 or later | Same objects as R7-SSS-1, plus test connection and analyze-run rows | Same run as R7-SSS-1; Q-SS-STORE | No — non-blocking |
| R7-SSS-3 | A fresh migration creates `rdbms_job_definitions` and `rdbms_job_runs`, and no table named `QRTZ_%` | [24.1 Operators see the background jobs run on schedule](../../epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-see-the-background-jobs-run-on-schedule.md) (E08-REQ-01) | 2019 or later | Same objects as R7-SSS-1 | Same run as R7-SSS-1; Q-SS-STORE | No — non-blocking |

## 4 — SQLite system store

No claim. SQLite is the zero-config default store and runs in-process, so the default test command covers it without an external database (INV-26).

## Claim counts

Release 1, in plan order (Decision Z3):

| Section | Data plane | System store | Total | Decision P3 identity claims | Console end-to-end claims |
|---|---|---|---|---|---|
| 1 PostgreSQL | 6 | 5 | 11 | 1 (RDB-PG-ID) | 1 (R7-CON-PG) |
| 2 Firebird | 20 | 1 | 21 | 1 (RDB-W6) | 1 (R7-CON-FB) |
| 3 SQL Server system store | 0 | 3 | 3 | 0 | 0 |
| 4 SQLite system store | 0 | 0 | 0 | 0 | 0 |
| **Total** | **26** | **9** | **35** | **2** | **2** |

The 45 claims [kept aside for the roadmap](#kept-aside-for-the-roadmap) are not counted here; with them the register holds 80 claims (the former 79 plus R7-CON-FB).

## How a designated run is reported

The agent posts one report per designated run and appends a row to the [run log](#run-log). The report is complete only when every item below is present.

- [ ] **Environment given:** the DevOps environment label, engine and exact build, driver and version, test host OS, and the date. Never a password or a connection string.
- [ ] **Designation:** the user's message that designated the run, and the exact claim IDs it named.
- [ ] **Source stories done:** for each designated claim, its source story is done; a claim whose story is not done is listed under "Left open".
- [ ] **Claims run:** each claim ID with the test class and method, and the command used (`dotnet test --filter "Category=RealDb&FullyQualifiedName~<class>"`, or the `@realdb` Playwright command for an `R7-CON-` claim).
- [ ] **Results:** per claim, confirmed or refuted, with the observed value (for example the error number or the row count). Each refuted claim names the bug opened against its source story.
- [ ] **Cleanup evidence:** the objects dropped, the evidence query ID and text, and its result of 0. A connection-only run states "no object created" with its query result; a None-reached run states that the connection failed first.
- [ ] **Left open:** each designated claim that did not run, and the reason.
- [ ] **Sign-off:** the user's sign-off message.

## Run log

| Date | Environment (label, engine, build) | Claims run | Confirmed | Refuted (bug) | Cleanup evidence | Sign-off |
|---|---|---|---|---|---|---|
| — | No designated run yet | — | — | — | — | — |

## Kept aside for the roadmap

Not in release 1 (Decision Z3). These claims return with their dialect packs and store providers on the product roadmap, in the roadmap container [`bmad-output/initiative-data-gateway-roadmap/`](../../../../initiative-data-gateway-roadmap/tickets/tickets.toml); no release-1 run designates them. Kept aside, in roadmap order: SAP SQL Anywhere; MySQL with the `mysql` store provider; MariaDB with the `mariadb` store provider; SQL Server 2012 and later as a dialect; SQL Server 2008 / 2008 R2. Oracle stays set aside. The former section "Other Linux-installable engines" was removed with slot 7 (Decision Z3). The claim text below is unchanged, apart from links that now point to the roadmap container.

| Roadmap section | Data plane | System store | Total | Decision P3 identity claims | Console end-to-end claims |
|---|---|---|---|---|---|
| SAP SQL Anywhere | 10 | 0 | 10 | 1 (SA-RDB-9) | 1 (R7-CON-SA) |
| MySQL | 8 | 1 | 9 | 1 (RDB-MY-5) | 1 (R7-CON-MY) |
| MariaDB | 6 | 1 | 7 | 1 (RDB-MA-5) | 1 (R7-CON-MA) |
| SQL Server 2012+ (dialect) | 13 | 0 | 13 | 2 (RD-SS-ID-1, RD-SS-ID-2; rerun on 2008) | 1 (R7-CON-SS) |
| SQL Server 2008 / 2008 R2 | 6 | 0 | 6 | 0 (reruns of SQL Server 2012+ are not counted again) | 1 (R7-CON-SS08) |
| Oracle (set aside) | 0 | 0 | 0 | 0 | 0 |
| **Total** | **43** | **2** | **45** | **5** | **5** |

### Roadmap cleanup evidence queries

| Query ID | Engine | Query (expected result 0) | Proves |
|---|---|---|---|
| Q-SA-USR | SAP SQL Anywhere | `SELECT COUNT(*) FROM SYS.SYSUSER WHERE user_name = 'gw_test_sa'` | The test owner and the tables and views it owned are gone |
| Q-SA-TAB | SAP SQL Anywhere | `SELECT COUNT(*) FROM SYS.SYSTAB WHERE table_name LIKE 'gw_test_%'` | No test object exists (connection-only runs) |
| Q-MY-TAB | MySQL, MariaDB | See [MySQL and MariaDB query text](#mysql-and-mariadb-query-text) | No `gw_rdb_<runId>_` table, view or MariaDB sequence remains |
| Q-MY-STORE | MySQL, MariaDB | See [MySQL and MariaDB query text](#mysql-and-mariadb-query-text) | No system store table remains |
| Q-SS-SCH | SQL Server | `SELECT COUNT(*) FROM sys.schemas WHERE name LIKE 'gwtest[_]%'` | No `gwtest_` schema remains; a schema cannot be dropped while it holds an object, so 0 also covers its tables, views, triggers and types |
| Q-SS-TYP | SQL Server | `SELECT COUNT(*) FROM sys.types WHERE is_user_defined = 1 AND SCHEMA_NAME(schema_id) LIKE 'gwtest[_]%'` | No test alias type remains |
| Q-SS-PRIN | SQL Server | `SELECT COUNT(*) FROM sys.database_principals WHERE name LIKE 'gwtest[_]%'` | No test database user remains; test users are created `WITHOUT LOGIN`, so no server login exists |

#### MySQL and MariaDB query text

Both queries use `|` as the `LIKE` escape character, so they return the same result whether or not the server `sql_mode` contains `NO_BACKSLASH_ESCAPES`. That mode appears only on a server that DevOps configured that way; the test never changes `sql_mode`.

```sql
-- Q-MY-TAB (expected 0)
SELECT COUNT(*) FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME LIKE 'gw|_rdb|_<runId>|_%' ESCAPE '|';

-- Q-MY-STORE (expected 0)
SELECT COUNT(*) FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND (TABLE_NAME LIKE 'rdbms|_%' ESCAPE '|' OR TABLE_NAME LIKE '|_|_EFMigrations%' ESCAPE '|');
```

### SAP SQL Anywhere

DevOps provides a SAP SQL Anywhere 17 server, with both driver modes where the host allows: the Core v2.1 provider on Windows and ODBC (`libdbodbc17_r.so`) on Linux. Every claim runs once per available driver mode. Design source: [SAP SQL Anywhere real-DB claims](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#real-db-claims).

| Claim ID | Claim | Source story | Engine/version needed | What the test creates | Cleanup + evidence query | Blocks anything? |
|---|---|---|---|---|---|---|
| SA-RDB-1 | Connection keys (`Host`/`ServerName`, `DBN`, `UID`, `PWD`, `AppInfo`) and forced settings are accepted by both drivers; `PROPERTY('ProductVersion')` returns `17.x`; wrong password → -103 (`connect-auth-failed`); `quoted_identifier` is On; a statement with 2,100 parameters is accepted (`MaxParameters`) | [Connect to SAP SQL Anywhere](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-connect-sql-anywhere.md) | SQL Anywhere 17 | Nothing | Q-SA-TAB | No — non-blocking |
| SA-RDB-2 | The Core v2.1 provider loads from the client directory on Windows; `SAException` derives from `DbException`; ODBC mode works on Linux with `libdbodbc17_r.so` | [Connect to SAP SQL Anywhere](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-connect-sql-anywhere.md) | SQL Anywhere 17; a Windows host with the SQL Anywhere 17 client and a Linux host with the ODBC driver | Nothing | Q-SA-TAB | No — non-blocking |
| SA-RDB-3 | Q1–Q4 and the fingerprint query run as written; `SYSDOMAIN.domain_name` values match the type map; identity text in `"default"` is `autoincrement`; the system-owner list holds; `HASH(…, 'SHA256')` is stable across runs and changes after `ALTER TABLE … ADD` | [Analyze SAP SQL Anywhere](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-analyze-sql-anywhere.md) | SQL Anywhere 17 | Owner `gw_test_sa` with the fixture tables and view | Drop the view, the tables and user `gw_test_sa`; Q-SA-USR | No — non-blocking |
| SA-RDB-4 | Positional `?` binds in collection order; NULL sorts first in ASC; `TOP n` with `CASE` keys pages without duplicates; `ESCAPE '\\'` escapes `%`, `_` and `[` | [Read SQL for SAP SQL Anywhere](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-read-sql-sql-anywhere.md) | SQL Anywhere 17 | `gw_test_sa.orders` with 120 rows (10 with `shipped_at` NULL) | Drop the table and user `gw_test_sa`; Q-SA-USR | No — non-blocking |
| SA-RDB-5 | An escaped `LIKE` pattern of exactly 126 bytes (`MaxLikePatternBytes`) matches as written; a longer pattern never reaches the server, because the core generator returns 400 `query-too-complex` | [Read SQL for SAP SQL Anywhere](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-read-sql-sql-anywhere.md) | SQL Anywhere 17 | Same table as SA-RDB-4 | Same run as SA-RDB-4; Q-SA-USR | No — non-blocking |
| SA-RDB-6 | `INSERT` per row + `SELECT @@identity` in one transaction, and the .NET type `@@identity` returns; `ON EXISTING UPDATE` and `ON EXISTING SKIP`; SQLCODEs -193, -196, -194, -198, -195, -209, -1091, -141, -143, -157, -158 and -638 through both drivers | [Write SQL and errors for SAP SQL Anywhere](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-write-sql-sql-anywhere.md) | SQL Anywhere 17 | `gw_test_sa.orders`, `order_lines` (FK), `order_tags`, a `CHECK (total >= 0)`, and rows | Drop the tables and user `gw_test_sa`; Q-SA-USR | No — non-blocking |
| SA-RDB-7 | Cancelling the command through the token returns -299 within the 30 s budget; `CommandTimeout` is ignored | [Write SQL and errors for SAP SQL Anywhere](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-write-sql-sql-anywhere.md) | SQL Anywhere 17 | Same tables as SA-RDB-6 (a 2-second `WAITFOR DELAY` creates nothing) | Same run as SA-RDB-6; Q-SA-USR | No — non-blocking |
| SA-RDB-8 | The `BigDecimal` read path: `GetValue` on `numeric(38,6)` and `numeric(127,0)` values reads back exactly through both drivers, which decides the `ProjectColumn` fallback `CAST(col AS VARCHAR(130))` (changed read goldens if a driver overflows `decimal`); ODBC `timestamp with time zone` binding and reading | [Read SQL for SAP SQL Anywhere](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-read-sql-sql-anywhere.md) | SQL Anywhere 17, both driver modes | Same table as SA-RDB-4, with `numeric(38,6)` and `numeric(127,0)` columns | Same run as SA-RDB-4; Q-SA-USR | No — non-blocking |
| SA-RDB-9 | Decision P3: an insert without the `AUTOINCREMENT` key generates it and `SELECT @@identity` returns it; an insert that supplies the key (WS10, `id 9001`) stores that value, and the next generated value is larger (S5, documented for version 12 only) | [Write SQL and errors for SAP SQL Anywhere](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-write-sql-sql-anywhere.md) | SQL Anywhere 17, both driver modes | Same tables as SA-RDB-6 | Same run as SA-RDB-6; Q-SA-USR | No — non-blocking |
| R7-CON-SA | In the console through the BFF, a developer connects a SAP SQL Anywhere connection, analyzes it, browses the SDL and `$metadata` tabs, pages a table in GraphQL and OData mode, and creates, updates, upserts and deletes a row through the playground | [SAP SQL Anywhere dialect pack](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/epic-gw-dialect-sql-anywhere.md) (Done when, console run) | SQL Anywhere 17, one driver mode | Owner `gw_test_sa` with `orders` and rows; the saved connection lives in the gateway's temporary SQLite store | Drop the table and user `gw_test_sa`; Q-SA-USR | No — non-blocking |

### MySQL

DevOps provides MySQL 9.7 LTS and 8.4 LTS. Each test creates only `gw_rdb_<runId>_` objects in the connection's database and drops them in a `finally` block. Design source: [MySQL digest real-database claims](../../../../research-data-gateway/digests/dialect-mysql.md#real-database-claims).

| Claim ID | Claim | Source story | Engine/version needed | What the test creates | Cleanup + evidence query | Blocks anything? |
|---|---|---|---|---|---|---|
| RDB-MY-1 | `SELECT VERSION(), @@SESSION.sql_mode` returns a parsable version and the server's mode; a wrong database gives 1049 → `connect-database-not-found` | [Connect to MySQL](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-connect-mysql.md) | 9.7 LTS or 8.4 LTS | Nothing | Q-MY-TAB | No — non-blocking |
| RDB-MY-2 | The catalog queries run; `COLUMN_TYPE` shows `tinyint(1)` but `int` without width; a functional unique index has `COLUMN_NAME` NULL; ordering by `CAST(TABLE_NAME AS BINARY)` works on utf8mb3 metadata; the fingerprint is equal on re-run and changes after `ADD UNIQUE INDEX` | [Analyze MySQL](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-analyze-mysql.md) | 9.7 LTS and 8.4 LTS | `gw_rdb_<runId>_` fixture tables and view | Drop every `gw_rdb_<runId>_` table and view; Q-MY-TAB | No — non-blocking |
| RDB-MY-3 | Paging 120 rows returns the reference sequence, NULLs included; `LIKE … ESCAPE '\|'` matches `\`, `%` and `_` literally under the default `sql_mode`, and with `NoBackslashEscapes=true` on a DevOps-configured server whose `sql_mode` has `NO_BACKSLASH_ESCAPES` (the test never changes `sql_mode`); `bigint unsigned`, `bit(1)`, `time` beyond 24 h (`-838:59:59`) and `decimal(65,30)` read as designed; `timestamp` returns session-zone clock time | [Read SQL for MySQL](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-read-sql-mysql.md) | 9.7 LTS and 8.4 LTS | `gw_rdb_<runId>_orders` with 120 rows | Drop the table; Q-MY-TAB | No — non-blocking |
| RDB-MY-4 | Per-row `INSERT` + `SELECT LAST_INSERT_ID()` returns each generated id; the row-alias upsert reports 1 on insert and 2 on update; 1062, 1452, 1048, 3819, 1146 and 1054 arrive with these numbers and map to their codes; a failing statement rolls the whole command back | [Write SQL and errors for MySQL](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-write-sql-mysql.md) | 9.7 LTS and 8.4 LTS | `gw_rdb_<runId>_orders`, `gw_rdb_<runId>_customers_pk` (CHECK), `gw_rdb_<runId>_order_lines` and rows | Drop the three tables; Q-MY-TAB | No — non-blocking |
| RDB-MY-5 | Decision P3: an insert without the `AUTO_INCREMENT` key returns the generated key through `LAST_INSERT_ID()`; an insert with a supplied key (MW12, `id 9001` and `9002`) stores it and a later generated key is larger; a supplied `0` generates a key under the default `sql_mode` (S7), and `WriteForm.SuppliedKeyQuery` (Decision P5 item 2 (2026-12-14), implementing P4 item 3) returns that generated key through `SELECT IF(@p0, @p0, LAST_INSERT_ID())` (WM-11). If `0` is stored instead, the returned key is `0` and the Write story's Notes record the observed behaviour | [Write SQL and errors for MySQL](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-write-sql-mysql.md) | 9.7 LTS and 8.4 LTS, default `sql_mode` | Same tables as RDB-MY-4 | Same run as RDB-MY-4; Q-MY-TAB | No — non-blocking |
| RDB-MY-6 | Decision M4: on a server whose `sql_mode` contains `NO_BACKSLASH_ESCAPES`, `Complete` sets `No Backslash Escapes=true`, and a value `a\b` written and read back through the pack is unchanged (S6) | [Connect to MySQL](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-connect-mysql.md) | 9.7 LTS or 8.4 LTS with `NO_BACKSLASH_ESCAPES` in the server `sql_mode` (a DevOps server setting; the test never changes `sql_mode`) | `gw_rdb_<runId>_escapes` and one row | Drop the table; Q-MY-TAB | No — non-blocking |
| RDB-MY-7 | Decision P5 item 2 (2026-12-14), implementing P4 item 3: on a server whose `sql_mode` has `NO_AUTO_VALUE_ON_ZERO`, a two-row insert and an upsert that supply `0` with `WriteForm.SuppliedKeyQuery` store `0`; the test checks the captured key and the read-back row. If the capture returns an older `LAST_INSERT_ID()` value, the pack changes `SuppliedKeyQuery` as the design states and updates the supplied-zero golden | [Write SQL and errors for MySQL](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-write-sql-mysql.md); [MySQL dialect design, Testing](../../../../arch-data-gateway/detail-design/dialects/mysql.md#testing) | 9.7 LTS or 8.4 LTS with `NO_AUTO_VALUE_ON_ZERO` in the server `sql_mode` (a DevOps server setting; the test never changes `sql_mode`) | Same tables as RDB-MY-4 | Same run as RDB-MY-4; Q-MY-TAB | No — non-blocking |
| R7-CON-MY | In the console through the BFF, a developer connects a MySQL connection, analyzes it, browses the SDL and `$metadata` tabs, pages a table in GraphQL and OData mode, and creates, updates, upserts and deletes a row through the playground | [MySQL dialect pack](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/epic-gw-dialect-mysql.md) (Done when, console run) | 9.7 LTS or 8.4 LTS | `gw_rdb_<runId>_orders` and rows; the saved connection lives in the gateway's temporary SQLite store | Drop the table; Q-MY-TAB | No — non-blocking |

#### MySQL system store

| Claim ID | Claim | Source story | Engine/version needed | What the test creates | Cleanup + evidence query | Blocks anything? |
|---|---|---|---|---|---|---|
| AC5-9 (MySQL) | The store migrates to `R7_Mcp`; a second active run → 1062 on the virtual `active_conn_id` unique index; a finished run and another connection's active run are accepted; after a migration is killed midway, `GET_LOCK` is released and the rerun succeeds | [25.5 Operators see the Firebird store provider verified before its experimental flag is removed](story-operators-see-the-firebird-store-provider-verified.md) | An empty MySQL 8.0+ database (connector floor; 8.4 LTS or 9.7 LTS). The test refuses to start when Q-MY-STORE is not 0 | All `rdbms_*` tables, `__EFMigrationsHistory` and test rows | Drop every created object; Q-MY-STORE | No — non-blocking |

### MariaDB

DevOps provides MariaDB 12.3 LTS, and 13.x or 10.5/10.6 where a row says so. Same object prefix and cleanup as MySQL. Design source: [MariaDB digest real-database claims](../../../../research-data-gateway/digests/dialect-mariadb.md#real-database-claims).

| Claim ID | Claim | Source story | Engine/version needed | What the test creates | Cleanup + evidence query | Blocks anything? |
|---|---|---|---|---|---|---|
| RDB-MA-1 | `SELECT VERSION(), @@SESSION.sql_mode` returns a `-MariaDB` version; a wrong password gives 1045 → `connect-auth-failed` | [Connect to MariaDB](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-connect-mariadb.md) | 12.3 LTS; 10.5 or 10.6 when provided | Nothing | Q-MY-TAB | No — non-blocking |
| RDB-MA-2 | A `JSON` column appears as `longtext` with a `json_valid` row in `CHECK_CONSTRAINTS`; a `UUID` column has `DATA_TYPE = 'uuid'`; a sequence is not read as a relation; a system-versioned table is a `Table`; `IS_GENERATED = 'ALWAYS'` for a virtual column; the fingerprint is equal on both runs | [Analyze MariaDB](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-analyze-mariadb.md) | 12.3 LTS | `gw_rdb_<runId>_` fixture tables (JSON, UUID, system-versioned) and a sequence | Drop every `gw_rdb_<runId>_` table, view and sequence; Q-MY-TAB | No — non-blocking |
| RDB-MA-3 | The MySQL read goldens return the reference row sequence, NULLs included; `LIKE … ESCAPE '\|'` matches literally; a `uuid` value reads as an RFC 4122 string, and the uuid seek pages without gaps | [Read SQL for MariaDB](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-read-sql-mariadb.md) | 12.3 LTS | `gw_rdb_<runId>_orders` (120 rows) and `gw_rdb_<runId>_devices` (uuid PK) | Drop both tables; Q-MY-TAB | No — non-blocking |
| RDB-MA-4 | A two-row `INSERT … RETURNING` returns both generated ids; `DELETE … RETURNING` returns the deleted row; the `VALUE()` upsert reports 1, then 2; 4025 and 1969 (`max_statement_time`) arrive with those numbers; on 13.x `UPDATE … RETURNING` returns the new values | [Write SQL and errors for MariaDB](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-write-sql-mariadb.md) | 12.3 LTS; 13.x when provided | `gw_rdb_<runId>_orders` (CHECK) and rows | Drop the table; Q-MY-TAB | No — non-blocking |
| RDB-MA-5 | Decision P3: an insert without the `AUTO_INCREMENT` key returns the generated key through `RETURNING`; an insert with a supplied key (AW10, `id 9001` and `9002`) stores and returns it, and a later generated key is larger; a supplied `0` returns a generated key under the default `sql_mode` (S1): the native behaviour of Decision P4 item 3 returns that generated key, not `0`, and upserts capture it with `WriteForm.SuppliedKeyQuery` (Decision P5 item 2 (2026-12-14), implementing P4 item 3) (AE-7) | [Write SQL and errors for MariaDB](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-write-sql-mariadb.md) | 12.3 LTS, default `sql_mode` | Same table as RDB-MA-4 | Same run as RDB-MA-4; Q-MY-TAB | No — non-blocking |
| R7-CON-MA | In the console through the BFF, a developer connects a MariaDB connection, analyzes it, browses the SDL and `$metadata` tabs, pages a table in GraphQL and OData mode, and creates, updates, upserts and deletes a row through the playground | [MariaDB dialect pack](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/epic-gw-dialect-mariadb.md) (Done when, console run) | 12.3 LTS | `gw_rdb_<runId>_orders` and rows; the saved connection lives in the gateway's temporary SQLite store | Drop the table; Q-MY-TAB | No — non-blocking |

#### MariaDB system store

| Claim ID | Claim | Source story | Engine/version needed | What the test creates | Cleanup + evidence query | Blocks anything? |
|---|---|---|---|---|---|---|
| AC5-9 (MariaDB) | Same checks as AC5-9 (MySQL) on MariaDB through the `mariadb` provider value: migrate to `R7_Mcp`, 1062 on a second active run, finished and other-connection runs accepted, lock released after a kill, rerun succeeds | [25.5 Operators see the Firebird store provider verified before its experimental flag is removed](story-operators-see-the-firebird-store-provider-verified.md) | An empty MariaDB 12.3 LTS database. The test refuses to start when Q-MY-STORE is not 0 | All `rdbms_*` tables, `__EFMigrationsHistory` and test rows | Drop every created object; Q-MY-STORE | No — non-blocking |

### SQL Server 2012 and later (dialect)

DevOps provides SQL Server 2022 or 2025, and 2012 or 2014 where a row says so. The test host runs Microsoft.Data.SqlClient 8.0.0 on Linux. Design source: [SQL Server digest real-DB claims](../../../../research-data-gateway/digests/dialect-sql-server.md#real-db-claims).

| Claim ID | Claim | Source story | Engine/version needed | What the test creates | Cleanup + evidence query | Blocks anything? |
|---|---|---|---|---|---|---|
| RD-SS-1 | SqlClient 8.0.0 connects with `Encrypt=Mandatory`; a wrong password gives 18456 → `connect-auth-failed` | [Connect to SQL Server](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-connect-sql-server.md) | 2022 or 2025 | Nothing | Q-SS-SCH | No — non-blocking |
| RD-SS-2 | From a Linux host, an unknown host and a closed port produce the `SqlException.Number` values the Connect mapper expects, or an inner `SocketException` → `connect-network-unreachable` | [Connect to SQL Server](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-connect-sql-server.md) | A Linux test host; no server needed | Nothing | None-reached | No — non-blocking |
| RD-SS-3 | The catalog queries return the created schema; the fingerprint (`Latin1_General_BIN2`) is unchanged on a re-run and changes after `ALTER TABLE … ALTER COLUMN status varchar(30)` | [Analyze SQL Server 2012+](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-analyze-sql-server.md) | 2022 or 2025; 2012 or 2014 when provided | Schemas `gwtest_<run>` and `gwtest_<run>_archive` with an alias type, identity, `rowversion`, computed column, filtered unique index and view; a `json` column only on 2025 | Drop the view, tables, alias type and both schemas; Q-SS-SCH and Q-SS-TYP | No — non-blocking |
| RD-SS-4 | Three keyset pages over a created table return every row once, including NULLs in a nullable order column, both ASC and DESC | [Read SQL for SQL Server 2012+](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-read-sql-sql-server.md) | 2022 or 2025 | Schema `gwtest_<run>` with `orders` (120 rows, 20 with NULL `shipped_at`) and a `type_zoo` row | Drop the tables and schema; Q-SS-SCH | No — non-blocking |
| RD-SS-5 | The `OUTPUT … INTO @out` forms return the inserted, updated and deleted rows on a table with an `AFTER INSERT, UPDATE, DELETE` trigger; `AffectedRows` equals the rows returned | [Write SQL and errors for SQL Server 2012+](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-write-sql-sql-server.md) | 2022 or 2025 | Schema `gwtest_<run>` with `orders` (trigger writing to `gwtest_<run>.audit`), `order_lines`, `customers_pk` (FK, CHECK, unique), `tags` (identity) and rows | Drop the trigger, tables and schema; Q-SS-SCH | No — non-blocking |
| RD-SS-6 | Two concurrent upserts of the same new key give one insert and one update, and no error 2627 | [Write SQL and errors for SQL Server 2012+](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-write-sql-sql-server.md) | 2022 or 2025 | Same objects as RD-SS-5 | Same run as RD-SS-5; Q-SS-SCH | No — non-blocking |
| RD-SS-7 | Errors 2627, 2601, 547 (FK and CHECK), 515, 208, 207, 544 and 8152 or 2628 surface with these numbers; the 547 message holds `FOREIGN KEY` or `CHECK`, also in a non-English session language (`SET LANGUAGE`, session only) | [Write SQL and errors for SQL Server 2012+](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-write-sql-sql-server.md) | 2022 or 2025 | Same objects as RD-SS-5 | Same run as RD-SS-5; Q-SS-SCH | No — non-blocking |
| RD-SS-8 | A `CommandTimeout` expiry (1 s against `WAITFOR DELAY`) surfaces as `Number = -2` | [Write SQL and errors for SQL Server 2012+](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-write-sql-sql-server.md) | 2022 or 2025 | Same objects as RD-SS-5 | Same run as RD-SS-5; Q-SS-SCH | No — non-blocking |
| RD-SS-9 | `LIKE @p0 ESCAPE '\'` with `%\[x]` matches only values ending in `[x]`, and `%50\%\_off%` only values containing `50%_off`; `DateTime2` Scale 3, `Time` Scale 0 and `DateTime` parameters compare equal to stored `datetime2(3)`, `time(0)` and `datetime` values | [Read SQL for SQL Server 2012+](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-read-sql-sql-server.md) | 2022 or 2025 | Same objects as RD-SS-4 | Same run as RD-SS-4; Q-SS-SCH | No — non-blocking |
| RD-SS-10 | No-return forms report `ExecuteNonQuery` = 1 for an upsert whether the row existed or not, and 0 for a key-only upsert of an existing row, on a table without triggers; a 1,000-row insert in one `VALUES` list succeeds, and a 1,001-row insert returns `write-limit-exceeded` with no row written (Decision P5; the derived-table branch is removed); `SET NOCOUNT ON` inside `sp_executesql` does not change the next command's count on the same pooled connection | [Write SQL and errors for SQL Server 2012+](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-write-sql-sql-server.md) | 2022 or 2025 | Same objects as RD-SS-5 | Same run as RD-SS-5; Q-SS-SCH | No — non-blocking |
| RD-SS-ID-1 | Decision P3: W13 (a key-supplied insert inside `SET IDENTITY_INSERT … ON; …; OFF;`) run as a test user granted only `SELECT, INSERT, UPDATE` on `tags` fails with error 1088, which maps to 403 `identity-override-denied`; the same insert as the owner stores the supplied `id` (W12–W15), and an omitted key is generated (W11). Rerun on 2008 (section 8) | [Write SQL and errors for SQL Server 2012+](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-write-sql-sql-server.md); [Write SQL and errors for SQL Server 2008](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/tickets/story-write-sql-sql-server-2008.md) | 2022 or 2025; rerun on 2008 or 2008 R2 when provided | The RD-SS-5 objects and test user `gwtest_<run>_w`, created with `CREATE USER gwtest_<run>_w WITHOUT LOGIN` (no server login) and granted only `SELECT, INSERT, UPDATE` on `tags` | Same run as RD-SS-5; drop the test user, then the schema; Q-SS-SCH and Q-SS-PRIN | No — non-blocking |
| RD-SS-ID-2 | Decision P3: on one session, W13 with an `id` that already exists fails with 2627 inside the batch after `SET IDENTITY_INSERT … ON`; a key-supplied insert into a second identity table `tags2` in a new command on the same connection then succeeds (no 8107), so `IDENTITY_INSERT` did not outlive the failed `sp_executesql` batch. Rerun on 2008 (section 8) | [Write SQL and errors for SQL Server 2012+](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-write-sql-sql-server.md); [Write SQL and errors for SQL Server 2008](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/tickets/story-write-sql-sql-server-2008.md) | 2022 or 2025; rerun on 2008 or 2008 R2 when provided | The RD-SS-5 objects plus `tags2` (identity); no extra user (it runs as the owner) | Same run as RD-SS-5; Q-SS-SCH | No — non-blocking |
| R7-CON-SS | In the console through the BFF, a developer connects a SQL Server connection, analyzes it, browses the SDL and `$metadata` tabs, pages a table in GraphQL and OData mode, and creates, updates, upserts and deletes a row through the playground | [SQL Server 2012+ dialect pack](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/epic-gw-dialect-sql-server.md) (Done when, console run) | 2022 or 2025 | Schema `gwtest_<run>` with `orders` and rows; the saved connection lives in the gateway's temporary SQLite store | Drop the table and schema; Q-SS-SCH | No — non-blocking |

### SQL Server 2008 / 2008 R2

No SQL Server 2008 environment exists today; these claims wait for DevOps to provide one. Design source: [SQL Server 2008 digest real-DB claims](../../../../research-data-gateway/digests/dialect-sql-server-2008.md#real-db-claims). Decision P3 (`SET IDENTITY_INSERT`) also applies to 2008: RD-SS-ID-1 and RD-SS-ID-2 (SQL Server 2012 and later, above) rerun here when the user designates them on a 2008 server, with the objects of RD-SS08-4 plus `tags2` and the test user `gwtest_<run>_w` (created `WITHOUT LOGIN`), and the cleanup evidence Q-SS-SCH and Q-SS-PRIN ([Write SQL and errors for SQL Server 2008](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/tickets/story-write-sql-sql-server-2008.md)). They are counted once, under SQL Server 2012 and later.

| Claim ID | Claim | Source story | Engine/version needed | What the test creates | Cleanup + evidence query | Blocks anything? |
|---|---|---|---|---|---|---|
| RD-SS08-1 | SqlClient 8.0.0 on Linux connects with a trusted certificate and `Encrypt=Mandatory`; `DetectAsync` reports major 10 and `serverGeneration=2008`. The run records the matrix `Encrypt=Mandatory\|Optional` × `TrustServerCertificate=true\|false`. If 8.0.0 cannot connect, the same run tries SqlClient 7.1.x and 6.1.x to choose the fallback line ([01](../../../../arch-data-gateway/detail-design/01-connections.md#sql-server-2008-decision-n1-2026-12-14)) | [Connect to SQL Server 2008](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/tickets/story-connect-sql-server-2008.md) | 2008 R2 SP3 at build 10.50.6542.0 or later; a Linux test host | Nothing | Q-SS-SCH | No — non-blocking |
| RD-SS08-2 | Against a build earlier than the TLS 1.2 update, connecting fails with `connect-tls-failed` and the TLS hint, with both `Encrypt=Mandatory` and `Encrypt=Optional` | [Connect to SQL Server 2008](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/tickets/story-connect-sql-server-2008.md) | A 2008 or 2008 R2 build without the TLS 1.2 update | Nothing | None-reached | No — non-blocking |
| RD-SS08-3 | `tables.sql`, `columns.sql`, `keys.sql`, `foreign-keys.sql` and `fingerprint.sql` run unchanged and return the created schema; the fingerprint is equal on both runs | [Analyze SQL Server 2008](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/tickets/story-analyze-sql-server-2008.md) | 2008 or 2008 R2 | Schemas `gwtest_<run>` and `gwtest_<run>_archive` with the 2008 fixture objects (view, tables, alias type) | Drop the view, tables, alias type and both schemas; Q-SS-SCH and Q-SS-TYP | No — non-blocking |
| RD-SS08-4 | Three keyset pages ASC and DESC on `shipped_at, id` return every row once; the `OUTPUT … INTO @out` insert, update, delete and upsert forms run unchanged, also on a table with an `AFTER` trigger | [Read SQL for SQL Server 2008](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/tickets/story-read-sql-sql-server-2008.md) (read part); [Write SQL and errors for SQL Server 2008](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/tickets/story-write-sql-sql-server-2008.md) | 2008 or 2008 R2 | Read: schema `gwtest_<run>` with `orders` (120 rows). Write: schema `gwtest_<run>` with `orders` (trigger to `audit`), `order_lines`, `customers_pk`, `tags` and rows | Drop the trigger, tables and schema; Q-SS-SCH | No — non-blocking |
| RD-SS08-5 | Errors 2627, 547, 515, 208 and 8152 keep their numbers | [Write SQL and errors for SQL Server 2008](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/tickets/story-write-sql-sql-server-2008.md) | 2008 or 2008 R2 | Same write objects as RD-SS08-4 | Same run as RD-SS08-4; Q-SS-SCH | No — non-blocking |
| R7-CON-SS08 | In the console through the BFF, a developer connects a SQL Server 2008 / 2008 R2 connection, analyzes it, browses the SDL and `$metadata` tabs, pages a table in GraphQL and OData mode, and creates, updates, upserts and deletes a row through the playground | [SQL Server 2008 dialect pack](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/epic-gw-dialect-sql-server-2008.md) (Done when, console run) | 2008 R2 SP3 at build 10.50.6542.0 or later; a Linux test host | Schema `gwtest_<run>` with `orders` and rows; the saved connection lives in the gateway's temporary SQLite store | Drop the table and schema; Q-SS-SCH | No — non-blocking |

### Oracle

Set aside by user decisions O1 and Z3 (2026-12-14). No claim is scheduled, and there is no Oracle store provider.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/epic-gw-u9-firebird-end-to-end.md
- policy — [Testing policy](../../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2) (Decisions N4 and O2)
- design — [00 flagged store providers](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#flagged-store-providers-r7), [00 migration locks](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#migration-locks-and-partial-ddl-recovery)
- design — release-1 dialect claims: [PostgreSQL](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#testing), [Firebird](../../../../arch-data-gateway/detail-design/dialects/firebird.md#real-database-claims)
- design — roadmap dialect claims (kept aside): [SAP SQL Anywhere](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#real-db-claims), [MySQL](../../../../arch-data-gateway/detail-design/dialects/mysql.md#testing), [MariaDB](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#testing), [SQL Server 2012+](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#testing), [SQL Server 2008](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#testing)
- roadmap — [roadmap container `initiative-data-gateway-roadmap`](../../../../initiative-data-gateway-roadmap/tickets/tickets.toml); spine [Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) (Decisions Z3 and Z4)
- history — [ef-store-probe-r6-1.md](../../../../research-data-gateway/digests/ef-store-probe-r6-1.md) (Decision M evidence, not a setup procedure)

## Notes

- Decision: 2026-12-14 (Decisions N5 and O2). This is a non-blocking register: the plan holds no environment setup, DevOps provides the databases, and the user designates the claims and signs off each run. The spike is `hitl`, and its entry carries an `unknown` that gates each run on the user's designation.
- Unknown: which DevOps-provided database environment does the user hand over, and which claim IDs does the user designate for the next run? Until the user answers, the board does not offer this spike as ready to start (Decisions O2 and N5).
- Decision: 2026-12-14 (Decision P1). Connect links point to the Connect story of each dialect pack.
- Decision: 2026-12-14 (user). PostgreSQL 19 is the first PostgreSQL acceptance target; 18 and 12 run when DevOps provides them. The PostgreSQL dialect stories name 19 first as well.
- Decision: 2026-12-14 (Decision P3). The identity claims keep the source IDs of the dialect Write SQL stories: RDB-PG-ID and RDB-W6 in release 1; SA-RDB-9, RDB-MY-5, RDB-MA-5, RD-SS-ID-1 and RD-SS-ID-2 (both rerun on 2008 and counted once) kept aside for the roadmap.
- Decision: 2026-12-14 (Decision P5 item 2, implementing P4 item 3; source: MySQL dialect design, Testing). RDB-MY-5 checks `WriteForm.SuppliedKeyQuery` under the default `sql_mode`; RDB-MY-7 checks the `NO_AUTO_VALUE_ON_ZERO` case. Both are kept aside for the roadmap.
- Decision: 2026-12-14 (Decision P5 item 1). RD-SS-10 checks a 1,000-row `VALUES` insert and the refused 1,001-row insert; the derived-table insert branch no longer exists. RD-SS-10 is kept aside for the roadmap.
- Decision: 2026-12-14 (source: SAP SQL Anywhere dialect design, Syntax per area and Notes). SA-RDB-5 checks the 126-byte `LIKE` boundary; a longer escaped pattern returns `query-too-complex` before any SQL is sent. SA-RDB-5 is kept aside for the roadmap.
- Decision: 2026-12-14 (Decision O2; former pack Done-when bullet). A pack's console end-to-end run on a real database (connect, analyze, page in GraphQL and OData, write through the playground) is a claim, because no database environment is planned: R7-CON-PG in release 1, and R7-CON-SA … R7-CON-SS08 kept aside for the roadmap. The Firebird console checks of stories 25.1–25.4 run in CI with mocked drivers.
- Decision: 2026-12-14 (architect r16; sources: the Decision O2 line above and the claim rows R7-CON-PG, R7-CON-SA … R7-CON-SS08). Each dialect pack's console end-to-end run on a real database is a claim, and PostgreSQL, the reference pack, has one, so the rule was never limited to non-reference packs: Firebird, the second release-1 pack, gets `R7-CON-FB` (source story 25.4, the end of the Firebird console journey 25.1–25.4). The release-1 register grows from 34 to 35 claims; the 45 roadmap claims stay kept aside, not deleted. The Firebird console checks of stories 25.1–25.4 still run in CI with mocked drivers, and R7-CON-FB stays non-blocking.
- Decision: 2026-12-14 (Decision P4, user). The SQL Safety plan is deferred and ignored; the register holds no SQL Safety claim.
- Decision: 2026-12-14 (Decision Z1, user). SQL Analysis is a separate plan for the legacy SQL endpoints, not deferred; it stays outside this register, which holds no SQL Safety claim.
- Decision: 2026-12-14 (product owner). The register was rewritten into the spike shape (then 79 claims). Story 5's former acceptance rows are claims AC5-8 and AC5-9 here with the same IDs. RDB-MY-7 and the six `R7-CON-` claims were added: 72 → 79 claims. The MySQL and MariaDB evidence queries use `ESCAPE '|'`, and the SQL Server test user is created `WITHOUT LOGIN`. This line replaces the earlier count and fix notes.
- Decision: 2026-12-14 (Decisions Z2–Z5 re-cut). Old E08 story 6 is now story 25.6, the non-blocking cross-slice task of release 1, placed in the last slice U9 (spine Testing policy). The register is trimmed to PostgreSQL, Firebird and the release-1 store providers SQLite, PostgreSQL, SQL Server and Firebird, in plan order PostgreSQL then Firebird: 34 claims. The 45 claims of SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+ as a dialect, SQL Server 2008 and the `mysql` and `mariadb` store providers moved unchanged under [Kept aside for the roadmap](#kept-aside-for-the-roadmap). Claim AC5-8 now migrates to `R4_BackgroundJobs`, because `R7_Mcp` is roadmap (Decision Z2). Source links and requirement tokens use the new story refs and ids.
- Decision: 2026-12-14 (Decision Z4). Spikes are exempt from the console rule, because a spike produces a list and run reports, not a feature: this spike carries no console acceptance.
- Assumption: the `R7-CON-` console claims run as Playwright tests tagged `@realdb` against the console, the BFF and a gateway on a temporary SQLite store, excluded from the default command.
- Risk: low — a refuted claim opens a bug against its source story, and nothing in the plan waits on this register.
