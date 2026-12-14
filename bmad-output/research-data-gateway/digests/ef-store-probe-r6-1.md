# EF Core store probe r6-1: migration locks and one-active-run index

**Date:** 2026-12-12/13. **Environment:** .NET SDK 10.0.201, Linux. No database server was reachable (Docker daemon down), so SQLite was tested live and the other providers were tested by offline DDL generation (`Database.GenerateCreateScript()`) and by reading `IHistoryRepository` from each provider.

**Packages (EF Core 10 line; the 11.x lines need net11.0):** Microsoft.EntityFrameworkCore.Sqlite 10.0.16, Microsoft.EntityFrameworkCore.SqlServer 10.0.16, Npgsql.EntityFrameworkCore.PostgreSQL 10.0.4, FirebirdSql.EntityFrameworkCore.Firebird 13.0.0 (first version on EF Core Relational 10.0.0 / net10.0; 14.0.0 is net11.0), MySql.EntityFrameworkCore 10.0.12, Oracle.EntityFrameworkCore 10.23.26400.

## Claims

| # | Claim | Evidence | Confidence |
|---|---|---|---|
| E1 | `HasFilter` on a unique index produces a correct partial or filtered index on SQLite, PostgreSQL and SQL Server | Generated DDL: `CREATE UNIQUE INDEX … ("ConnectionId") WHERE "Status" IN ('pending','running')` (SQL Server uses `[ ]`) | High |
| E2 | MySql.EntityFrameworkCore and Oracle.EntityFrameworkCore drop `HasFilter` without error and emit a plain unique index | Generated DDL: `CREATE UNIQUE INDEX … (ConnectionId);` with no predicate | High |
| E3 | Firebird provider 13.0.0 turns `HasFilter` into `CREATE UNIQUE INDEX … COMPUTED BY ("Status" IN ('pending','running'))`, a unique index over a boolean | Generated DDL | High |
| E4 | Firebird provider 13.0.0 drops `HasComputedColumnSql` and emits a plain `BIGINT` column | Generated DDL: `"ActiveConnectionId" BIGINT` | High |
| E5 | A generated column plus a unique index works in the DDL of SQLite (`AS (…) STORED`), PostgreSQL (`GENERATED ALWAYS AS (…) STORED`), SQL Server (`AS … PERSISTED`, EF adds `WHERE … IS NOT NULL`), MySQL (virtual `AS (…)`) and Oracle (virtual `AS (…)`) | Generated DDL | High |
| E6 | On SQLite both variants reject a second active run for the same connection and accept finished runs and other connections | Live: error 2067 `UNIQUE constraint failed` for both variants | High |
| E7 | `LockReleaseBehavior`: SQLite Explicit, SQL Server Connection, PostgreSQL Transaction, Firebird Explicit, MySQL Connection, Oracle Explicit | Reflection on each provider's `IHistoryRepository` | High |
| E8 | Lock statements: SQL Server `sp_getapplock @Resource='__EFMigrationsLock', @LockOwner='Session'`; MySQL `GET_LOCK('__EFMigrationsLock',-1)`; PostgreSQL `LOCK TABLE`; Firebird uses a `__EFMigrationsLock` table; Oracle's mechanism was not found in the assembly strings | UTF-16 strings in the provider DLLs | High (Oracle: unknown) |
| E9 | SQLite: a process killed during `Migrate()` leaves the `__EFMigrationsLock` row, the migration is not committed (no table, empty history), and the next `Migrate()` waits until cancelled | Live: killed at about 6 s; rerun `TaskCanceledException` after 15,017 ms | High |
| E10 | SQLite: deleting the stale row unblocks migration | Live: `migrate OK in 890 ms`; lock table empty afterwards | High |
| E11 | Quartz 4.10.0: `Shutdown(true)` does not cancel a running job's token; `Interrupt(JobKey)` before shutdown does | Live: 4,587 ms and not cancelled, versus 34 ms and cancelled (see background-jobs-r5-1) | High |

## Not verified (needs a real server)

- Live lock release on PostgreSQL, SQL Server and MySQL after a killed process. E7 and E8 say it is released with the session or transaction.
- Firebird and Oracle engine behavior for the raw-SQL expression index and for killed migrations.
