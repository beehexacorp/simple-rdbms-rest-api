# 00 — System store and bootstrap

**Answer first.** The gateway keeps its own metadata (connections, snapshots, annotations, settings, job definitions and runs; MCP keys are roadmap, Decision Z2) in a **system store**. The system store is separate from the **data plane**, which holds the customer target databases. The store defaults to SQLite in `{dataDir}`. It is created automatically, and EF Core migrations run at startup. The variables `RDBMS_STORE_PROVIDER` and `RDBMS_STORE_CONNECTION` select a different store. The setup API and the wizard test and migrate the candidate store, then write `{dataDir}/system.env`; the change applies only on restart (no hot swap, decision L). The [data model](#data-model-authoritative-decision-l-2026-12-12) below is the one authoritative list of store tables. Secrets are encrypted with a machine-bound key ring kept outside the store. A copy of the store stolen from this machine cannot be decrypted on another machine. There is no data-migration guarantee (decision 2026-12-12): if the key ring cannot decrypt a stored secret (moved server, lost keys), the gateway still starts, flags that connection `credentials-unreadable`, and the user re-enters its connection string and re-runs analyze. Basis: D10–D13 and their direction entries in [ideas.md](../../brainstorm-data-gateway/ideas.md). D10–D12 replace D9. Release 1 (Decisions Z2 and Z3, 2026-12-14): the system mode, the MCP keys table and the `mysql` and `mariadb` store providers are on the product roadmap; their design below is kept and marked roadmap.

## Bootstrap configuration

These settings are read before the store exists, so they come only from the environment or a file.

| Variable | Default | Meaning |
|---|---|---|
| `RDBMS_DATA_DIR` | Windows `%ProgramData%/Beehexa/SimpleRdbms`; Linux `/var/lib/beehexa/simple-rdbms`; container `/data` | Root for `rdbms.db`, `system.env`, `keys/` |
| `RDBMS_STORE_PROVIDER` | `sqlite` | Release 1: `sqlite`, `postgres`, `sqlserver` (verified); `firebird` behind `RDBMS_STORE_EXPERIMENTAL=true` until its verification passes in slice U9 ([flagged providers](#flagged-store-providers-r7)). `mysql` and `mariadb` are roadmap with their dialect packs (Decision Z3) and are rejected as unknown providers in release 1 |
| `RDBMS_STORE_CONNECTION` | `Data Source={dataDir}/rdbms.db` | Store connection string. In `system.env` it is stored encrypted as `enc:v1:<payload>`. |
| `RDBMS_MASTER_KEY` / `RDBMS_MASTER_KEY_FILE` | none | Required in containers (see key management) |
| `ASPNETCORE_URLS` | `http://0.0.0.0:5000` | The one gateway port (control and data route groups share it, decision 2026-12-12) |
| `RDBMS_DEV_MODE` | false | Allows an ephemeral key in development only |
| `RDBMS_PUBLIC_URL` | none (the request's own scheme and host) | Roadmap, not in this plan (Decision Z2): read only by MCP. Public base URL of the gateway as clients reach it through ingress, e.g. `https://rdbms.example.internal`; [07](07-mcp.md) builds the MCP URL `{RDBMS_PUBLIC_URL}/mcp` that `GET /api/v1/system/mcp-info` returns |

**Precedence:** process environment, then `{dataDir}/system.env`, then the built-in SQLite default. The first source that defines a key wins. The health endpoint reports which source supplied each key, without its value.

## Route groups (D13)

| Plane | Routes | MCP access (roadmap, Decision Z2) |
|---|---|---|
| Control | `/api/v1/system/*`, `/api/v1/connections/**` CRUD, `/api/v1/connections/{id}/schema/annotations` | Annotations only, through MCP tools that run in-process |
| Data | `/api/v1/connect`, `/api/v1/analyze`, `/graphql`, `/odata`; `/mcp` is roadmap | Yes |

Decision 2026-12-12: the gateway is **one service on one port**, like other HexaSync backends. The two planes are separate `MapGroup` route groups and DDD modules in code only; there is no separate admin port, no `127.0.0.1` binding and no `RequireHost` port filter. The BFF reaches every route on the cluster network ([08](08-bff-and-client.md#bff-configuration)). In release 1 ingress exposes no gateway path, so control routes are never published outside the cluster; when MCP returns from the roadmap, ingress exposes only `/mcp` by path (Decision Z2).

## Startup sequence

Order (decision 2026-12-12): **load key ring → open store → migrate → create canary if missing → verify canary**. A key mismatch never stops the gateway and never blocks the whole data plane; only the affected connections fail.

```mermaid
sequenceDiagram
  participant H as Host
  participant C as Config loader
  participant K as Key ring
  participant S as System store
  participant D as Routes
  H->>C: Load env, then system.env, then defaults
  C-->>H: Provider, connection, dataDir, port
  H->>K: 1. Load {dataDir}/keys with the machine protector
  alt Container and no master key, outside dev mode
    K-->>H: Fail: master-key-required (exit 1)
  end
  H->>C: Decrypt RDBMS_STORE_CONNECTION if prefixed enc:v1
  alt Store connection cannot be decrypted
    C-->>H: store-connection-unreadable: start setup routes only; operator re-enters the store
  end
  H->>S: 2. Open (SQLite: create file, WAL, busy_timeout 5000 ms)
  alt Store unreachable at boot
    H->>S: Retry with backoff (1 s doubling, cap 60 s) until reachable; setup routes answer, store routes 503 store-unavailable
  end
  H->>S: 3. Acquire migration lock, Database.Migrate(), seed defaults, release lock
  H->>S: 3b. Mark analyze runs left running or pending as failed (interrupted-by-restart)
  H->>S: 4. Create the canary if missing
  H->>K: 5. Verify the canary
  alt Canary fails (moved server, lost keys)
    K-->>H: keyRing.canary = mismatch (health warning)
    H->>S: Flag connections whose data key cannot be unwrapped: CredentialsReadable=false (credentials-unreadable)
  end
  H->>D: Start control and data route groups on the one port
  H->>H: 6. Raise store-ready → start Quartz scheduler and reconcile jobs ([12](12-background-jobs.md#runtime-decision-k-quartznet-4100-ramjobstore))
  Note over H,D: Until store-ready, store routes return 503 store-unavailable and the scheduler is not started
```

| Boot rule (decision L) | Behavior |
|---|---|
| Store unreachable at boot | The host does not exit. It retries opening the store with backoff (1 s, doubling, cap 60 s) and logs each failure; setup and health routes answer, store routes return 503 `store-unavailable`, the scheduler stays stopped. There is **no automatic fallback** to a previous store; see [manual rollback](#store-switch-sequence) |
| SQLite volume | `{dataDir}` must be a **local** volume (local disk or block device). WAL needs shared memory and POSIX locks, which network file systems (NFS, SMB, Azure Files) do not guarantee; the gateway logs a warning when it detects a network mount |
| `SQLITE_BUSY` | Store writes retry with backoff (50 ms, doubling, 5 attempts within the 5 s `busy_timeout`); after that the request returns 503 `store-unavailable` and a job run logs and ends |
| Stale migration lock | See [migration locks and partial DDL](#migration-locks-and-partial-ddl-recovery) |

| Situation | Behavior |
|---|---|
| Canary ok | Normal start |
| Canary mismatch | Gateway starts. `/readyz` stays 200; `GET /api/v1/system/health` shows `keyRing.canary: "mismatch"` and `unreadableConnections: n`. The canary is not overwritten while any connection is flagged, so the warning persists until the user re-enters or deletes those connections; then the next start re-creates it under the current key ring |
| One connection undecryptable | That connection shows `CredentialsReadable=false`, reason `credentials-unreadable`, health `failing` in list and detail ([01](01-connections.md#connection-health-conditions-decision-2026-12-12)). Calls that need its secret return 409 `credentials-unreadable`. The user re-enters it with `PUT /api/v1/connections/{id}` (new connection string → new data key) and re-runs analyze. Other connections keep working |
| Store connection in `system.env` undecryptable | Gateway starts with setup routes only; health reports `store-connection-unreadable`; the operator re-enters the store in the wizard or by env |

## Store readiness and the job scheduler (decision K, 2026-12-12)

The background-job scheduler (Quartz.NET `RAMJobStore`, [12](12-background-jobs.md)) needs the job tables, so it starts only after a **store-ready** event. Until then only control-plane setup and settings work. Delivery (Decision N, 2026-12-14): R2 raises store-ready (it gates store routes from R2 on); the scheduler and the job tables ship in R4 and subscribe to the same event.

| Path | When | What the user sees |
|---|---|---|
| Zero-config (default) | No `RDBMS_STORE_*` and no `system.env` | SQLite is created and migrated at startup (job tables + the job definitions seeded by each shipped slice), store-ready fires immediately, the scheduler starts, and the user adds target connections |
| Store not usable | Store connection unreadable, or store unreachable at boot (retried with backoff) | Gateway runs setup/settings routes only; store routes return 503 `store-unavailable`; scheduler **not started** |
| Configured store | Operator configures a store in Settings → Test → Save → Restart | Save migrates the candidate store and writes `system.env`; on restart the gateway opens it (migrations already applied), store-ready fires, the scheduler starts and reconciles → user adds target connections. **No `QRTZ_*` tables** |

```mermaid
sequenceDiagram
  actor U as Operator
  participant G as Gateway host
  participant S as System store (EF)
  participant Q as Quartz scheduler (RAMJobStore)
  G->>G: Start; resolve store config
  alt Store opens (zero-config SQLite or configured store)
    G->>S: Database.Migrate(), seed settings and job definitions of shipped slices
    G->>Q: store-ready → Start() + reconcile
  else Store unreadable or unreachable
    Note over G,Q: Setup and settings routes only; scheduler not started; open retried with backoff
  end
  U->>G: Add target connections (reconciler adds per-connection jobs)
```

### Store switch sequence

Decision L (2026-12-12): a store switch is **restart-only**. The running gateway never swaps its store and never pauses the scheduler for a switch; the new store is used only after the operator restarts the process.

```mermaid
sequenceDiagram
  actor U as Operator
  participant G as Gateway (running on old store)
  participant N as Candidate store
  participant F as {dataDir}/system.env
  U->>G: POST /system/store/test (candidate)
  G->>N: Open, read server version
  G-->>U: 200 version, or 422 store-test-failed
  U->>G: PUT /system/store (same candidate)
  G->>N: Acquire migration lock, Database.Migrate(), seed, release
  alt Migration fails
    G-->>U: 422 store-migration-failed (system.env unchanged)
  end
  G->>F: Copy system.env → system.env.prev; write new system.env (temp, fsync, rename, 0600)
  G-->>U: 200 restartRequired: true
  Note over G: Keeps serving on the old store until restarted
  U->>G: Restart (POST /system/restart, service manager or container restart)
  G->>N: Boot on the new store (startup sequence above)
```

| Case | Behavior |
|---|---|
| New store unreachable on the next boot | The gateway logs the failure and keeps retrying with backoff (boot rule above). It does **not** fall back to the old store automatically |
| Manual rollback | Stop the gateway, restore `{dataDir}/system.env.prev` over `{dataDir}/system.env` (or unset the `RDBMS_STORE_*` variables that point to the new store), start the gateway. The old store is unchanged, because nothing is copied or deleted (decision A) |
| Old store | Left as is; no copy job. Connections are re-created on the new store |

Single instance only (INV-23); multi-instance would need a store lease (deferred).

## Provider and migration strategy (D11)

| Rule | Detail |
|---|---|
| One DbContext | `GatewayDbContext`; the provider is chosen at startup |
| One migrations assembly per provider | `Beehexa.Rdbms.Store.Migrations.Sqlite`, `.Postgres`, `.SqlServer`, `.Firebird` in release 1 (`.MySql` is roadmap, Decision Z3), selected with `MigrationsAssembly(...)` |
| Neutral model | ULID string ids (26 chars), `DateTimeOffset` stored with a UTC converter, JSON stored as text, no provider-specific column types |
| Names | Table prefix `rdbms_`; identifiers ≤ 30 chars, within Firebird 3.0's 31-byte identifier limit (FB-1 in the [Firebird digest](../../research-data-gateway/digests/dialect-firebird.md)), Firebird 3.0 being the minimum Firebird version |
| Lock | Two layers. (1) Our OS file lock on `{dataDir}/migrate.lock`, taken before `Migrate()` and released by the OS when the process dies, so a held file lock always means a live gateway. (2) EF Core 10's own migration lock, whose release behavior differs per provider (read from `IHistoryRepository.LockReleaseBehavior`, probe 2026-12-12): SQL Server `Connection` (`sp_getapplock … @LockOwner='Session'`), MySQL `Connection` (`GET_LOCK('__EFMigrationsLock',-1)`), PostgreSQL `Transaction` (`LOCK TABLE`), SQLite / Firebird `Explicit` (a `__EFMigrationsLock` row or provider equivalent that survives a killed process). See [recovery](#migration-locks-and-partial-ddl-recovery) |
| CI gate | Generate migrations for each provider and diff them. A provider missing a migration fails the build. |
| Release 1 | SQLite, PostgreSQL and SQL Server verified (golden DDL snapshot tests by default; designated real-DB migration tests per the [spine testing policy](../arch-data-gateway.md#testing-policy-decisions-n4-and-o2)). Firebird requires `RDBMS_STORE_EXPERIMENTAL=true` until it passes the [flagged-provider verification](#flagged-store-providers-r7) in slice U9. MySQL and MariaDB are roadmap store providers (Decision Z3): their only justification was the per-dialect store list of D10, which follows the dialect packs, the same reason Decision O1 dropped the Oracle store provider; they return with the MySQL and MariaDB packs. Oracle is not a store provider while it is set aside (Decisions O1 and Z3). |

EF Core is used **only** for the system store (migrations, connection management, settings, annotations). The data plane runs generated SQL through raw ADO.NET (`DbCommand`/`DbDataReader`) over the driver of each dialect (Decision P2, 2026-12-14; no Dapper). EF Core 11 targets `net11.0`, so the gateway pins the latest EF Core **10.0.x** line that targets `net10.0` (NuGet checked 2026-12-12).

| Provider | EF package (latest supporting .NET 10, checked 2026-12-12) | Status |
|---|---|---|
| sqlite | Microsoft.EntityFrameworkCore.Sqlite 10.0.16 | ✅ release 1 |
| postgres | Npgsql.EntityFrameworkCore.PostgreSQL 10.0.4 | ✅ release 1 |
| sqlserver | Microsoft.EntityFrameworkCore.SqlServer 10.0.16 | ✅ release 1 |
| mysql | MySql.EntityFrameworkCore 10.0.12 (Oracle official). Pomelo rejected: latest stable is 9.0.0 (EF Core 9), no .NET 10 release. OQ-7 closed 2026-12-12 | Roadmap (Decision Z3); 🚩 flag when it returns |
| mariadb | MySql.EntityFrameworkCore 10.0.12 with the `.MySql` migrations assembly. Oracle's EF Core page lists only "MySQL 8.0 or later" and does not name MariaDB ([MySQL docs](https://dev.mysql.com/doc/connector-net/en/connector-net-entityframework-core.html), read 2026-12-14), so MariaDB is its own provider value with its own flag | Roadmap (Decision Z3); 🚩 flag when it returns |
| firebird | FirebirdSql.EntityFrameworkCore.Firebird 13.0.0 (EF Core Relational 10.0.0, `net10.0`) | 🚩 flag until verified in U9 |

Supported store engine versions follow each EF provider's own statement, not the data-plane dialect minimums in [01](01-connections.md): the EF Core SQL Server provider supports **SQL Server 2019 onwards** ([Microsoft Learn](https://learn.microsoft.com/en-us/ef/core/providers/sql-server/), read 2026-12-14), so SQL Server 2008–2017 can be data-plane targets but never the system store; MySql.EntityFrameworkCore needs MySQL 8.0 or later.

### Flagged store providers (R7)

R7 [story 5](../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/story-operators-see-the-firebird-store-provider-verified.md) removes the flag one provider at a time. In release 1 only its Firebird part is planned, in slice U9; the `mysql` and `mariadb` rows below are roadmap and return with their dialect packs (Decision Z3). The gateway keeps the verified set in one code table, `StoreProviderCatalog` (`provider`, EF package, migrations assembly, `verified`). `GET /api/v1/system/store` lists every provider with `experimental: !verified`; selecting an unverified provider without `RDBMS_STORE_EXPERIMENTAL=true` returns 400 `provider-experimental`.

| Provider | Why it is flagged | Verification before the flag is removed |
|---|---|---|
| `mysql` (roadmap, Decision Z3) | `HasFilter` is silently dropped (E2), so the one-active-run index needs the generated column `active_conn_id`; DDL is not transactional, so a failed migration can be half applied | Golden DDL equals the reviewed script for all migrations `R2_SystemStore` … `R7_Mcp`; designated real-DB run: migrate, kill mid-migration and confirm `GET_LOCK` was released, second active run → error 1062, finished run accepted |
| `mariadb` (roadmap, Decision Z3) | Same as `mysql`, plus the connector does not name MariaDB as supported | Same golden DDL as `mysql`; designated real-DB run on MariaDB with the same checks |
| `firebird` | Provider 13.0.0 mis-generates `HasFilter` and drops computed columns (E3, E4), so the index is raw SQL; engine behavior is untested | Golden DDL including the raw `COMPUTED BY (CASE …)` index; designated real-DB run: migrate, kill mid-migration, stale `__EFMigrationsLock` row cleared, second active run → `-803` |

Provider family check (roadmap with the `mysql` and `mariadb` providers): when the provider is `mysql` or `mariadb`, the store test and the boot open read `SELECT VERSION()`; a version string containing `MariaDB` under `mysql`, or one without it under `mariadb`, fails with 422 `store-test-failed` ("The server is MariaDB; choose the mariadb provider") so a verified value cannot carry an unverified engine.

Verification layout (moved from [R7 story 5](../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/story-operators-see-the-firebird-store-provider-verified.md), 2026-12-14): the Firebird and MySQL migrations assemblies (`Beehexa.Rdbms.Store.Migrations.Firebird`, `.MySql`; MariaDB uses `.MySql` with its own provider value) hold `R2_SystemStore` … `R7_Mcp`. Each script from `IMigrator.GenerateScript(from, to)` (no connection opened) is compared with `GoldenAssert` to the reviewed golden `gateway/tests/goldens/store/<provider>/<migration>.sql`; the `mariadb` scripts equal the `mysql` scripts byte for byte. The one-active-run index is the virtual column `active_conn_id AS (CASE WHEN status IN ('pending','running') THEN connection_id END)` with a unique index on MySQL and MariaDB, and `CREATE UNIQUE INDEX … ON rdbms_analyze_runs COMPUTED BY (CASE WHEN status IN ('pending','running') THEN connection_id END)` on Firebird. The opt-in real-DB test classes read their connection details only from `RDBMS_REALDB_FIREBIRD_STORE`, `RDBMS_REALDB_MYSQL_STORE` and `RDBMS_REALDB_MARIADB_STORE`, which are never committed; their claims are AC5-8 and AC5-9 in the [Real-DB claims list](../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md).

Real-database runs follow the [spine testing policy](../arch-data-gateway.md#testing-policy-decisions-n4-and-o2) as corrected for R7: the environments are prepared by DevOps and handed over by the user, who supplies the connection details; the test never installs, downloads or starts a server. A run needs an **empty** database, schema or user supplied for the test, refuses to start when `rdbms_*` or `__EFMigrations*` objects already exist there, and drops every object it created afterwards, proving it with a catalog query that returns zero such objects.

### Migration locks and partial DDL recovery

| Situation | Behavior (SP-2 probe 2026-12-12, [r6](../../research-data-gateway/digests/ef-store-probe-r6-1.md)) |
|---|---|
| Process killed while migrating on SQLite | **Live-verified:** the migration did not commit (no table, empty `__EFMigrationsHistory`) but the `__EFMigrationsLock` row stayed. The next `Migrate()` waited until cancelled (15 s test). After deleting the row it migrated in 890 ms. **Automatic cleanup:** the bootstrap takes the `{dataDir}/migrate.lock` OS file lock first; if it gets it, no other gateway is alive, so for `Explicit` providers (SQLite, Firebird) it deletes any `__EFMigrationsLock` row, logs `stale-migration-lock-cleared` with the row timestamp, then runs `Migrate()` with the boot timeout. No operator step |
| Process killed on SQL Server, MySQL, MariaDB, PostgreSQL | The EF lock is tied to the session or transaction (`Connection` / `Transaction`), so the server releases it when the connection drops. No cleanup. Taken from provider code, not live-tested (no server in the probe); the designated checks in [R7 story 6](../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) confirm it |
| Migration fails midway on SQLite, PostgreSQL, SQL Server | DDL is transactional; EF runs each migration in a transaction, so it rolls back and the next start retries. SQLite live-verified (killed migration left no objects) |
| Migration fails midway on MySQL, MariaDB (flagged) | DDL commits implicitly, so a migration can be half applied. Recovery: restore the store from backup, or drop the objects the failed migration created (from its script) and restart. One reason these stay behind `RDBMS_STORE_EXPERIMENTAL` |
| Migration fails midway on Firebird (flagged) | DDL is transactional in the engine; the provider's multi-statement behavior is not live-verified; treat like MySQL until a Firebird store is tested |

## Data model (authoritative, decision L, 2026-12-12)

This table is the single list of system-store tables. Detail designs describe behavior and point here for columns. Common rules: ids are ULID `text(26)`; times are `DateTimeOffset` stored as UTC; JSON is `text`; `row_version` is a ULID `text(26)` used as the `ETag` for `If-Match`; names are ≤ 30 chars. Each table has **at most one cascade path** from `rdbms_connections`, because SQL Server rejects multiple cascade paths; secondary references are plain indexed columns.

| Table (slice) | Columns (type) | PK / FK | Indexes | Cascade |
|---|---|---|---|---|
| `rdbms_settings` (R2) | `key` text, `value` text, `description` text, `updated_at` timestamptz, `updated_by` text (caller kind `console`/`api`/`seed`; `mcp` is roadmap, Decision Z2), `row_version` text | PK `key` | — | — |
| `rdbms_canary` (R2) | `id` text (`canary`), `protected_value` text, `created_at` timestamptz | PK `id` | — | — |
| `rdbms_job_definitions` (R4) | `job_key` text, `description` text, `enabled` bool, `schedule_kind` text, `interval_seconds` int null, `cron` text null (Quartz 6–7 fields), `stagger_seconds` int, `jitter_percent` int, `max_concurrency` int, `timeout_seconds` int, `misfire_policy` text, `backoff_policy` text (JSON), `scope` text, `options` text (JSON), `updated_at` timestamptz, `row_version` text, `search_text` text | PK `job_key` | — | — |
| `rdbms_job_runs` (R4) | `id` text, `job_key` text, `connection_id` text null, `trigger` text, `started_at` timestamptz, `finished_at` timestamptz null, `outcome` text, `error_code` text null, `message` text null, `duration_ms` int null, `consecutive_failures` int, `snapshot_id` text null (drift job: snapshot compared), `search_text` text | PK `id`; FK `job_key` → definitions (restrict); `connection_id` not a FK (runs outlive a deleted connection until retention) | `(job_key, started_at desc)`, `(connection_id, started_at desc)` | — |
| `rdbms_search` (R2, SQLite only) | FTS5 virtual table `(entity, id, text)` created by raw SQL in the migration | — | FTS5 | Rows removed in the same `SaveChanges` as their entity |
| `rdbms_connections` (R3) | `id` text, `name` text, `dialect` text, `connection_string_protected` text, `redacted_preview` text, `server_version` text null, `capabilities` text (JSON) null, `environment` text (default `production`; roadmap, Decision Z2: not in the release-1 `R3_Connections` migration), `policy` text (JSON), `tags` text (JSON array), `health` text (default `unknown`), `last_connected_at` timestamptz null, `annotations_version` int (default 0; added by R4), `search_text` text, `created_at`, `updated_at` timestamptz, `row_version` text | PK `id` | unique `name`; `health`; `created_at` | Parent of every per-connection table |
| `rdbms_conn_keys` (R3) | `connection_id` text, `wrapped_dek` text, `created_at` timestamptz | PK + FK `connection_id` → connections | — | Delete with connection |
| `rdbms_connection_conditions` (R3) | `connection_id` text, `type` text, `status` text (`true`/`false`/`unknown`), `reason` text null, `message` text null, `run_id` text null (`Analyzed` only: run that set it), `snapshot_id` text null (`SchemaCurrent` only: snapshot it describes), `last_transition_at` timestamptz, `last_checked_at` timestamptz null | PK `(connection_id, type)`; FK `connection_id` → connections | `reason` | Delete with connection |
| `rdbms_job_overrides` (R4) | `job_key` text, `connection_id` text, `enabled` bool null, `interval_seconds` int null, `updated_at` timestamptz, `row_version` text | PK `(job_key, connection_id)`; FK `connection_id` → connections; FK `job_key` → definitions (restrict) | — | Delete with connection |
| `rdbms_snapshots` (R4) | `id` text, `connection_id` text, `version` int, `hash` text, `previous_hash` text null, `is_current` bool, `server_version` text, `options` text (JSON: include/exclude/views used), `live_fingerprint` text null, `content` text (JSON), `diff` text (JSON) null, `created_at` timestamptz | PK `id`; FK `connection_id` → connections | unique `(connection_id, version)`; `(connection_id, is_current)` | Delete with connection. One `is_current` per connection is kept by the analyze finishing transaction, which the one-active-run index already serializes |
| `rdbms_annotations` (R4) | `id` text, `connection_id` text, `table_name` text, `column_name` text (`''` for table-level notes; the API shows `null`), `note` text null (≤ 4,000), `examples` text (JSON), `enum_values` text (JSON), `hidden` bool, `author` text, `version` int, `updated_at` timestamptz, `row_version` text, `search_text` text | PK `id`; FK `connection_id` → connections | unique `(connection_id, table_name, column_name)` (`''` instead of NULL so the index behaves the same on every provider) | Delete with connection |
| `rdbms_annot_history` (R4) | `id` text, `annotation_id` text, `connection_id` text, `version` int, `note`, `examples`, `enum_values`, `hidden`, `author`, `created_at` | PK `id`; FK `annotation_id` → annotations; `connection_id` not a FK (single cascade path) | unique `(annotation_id, version)`; `connection_id` | Delete with annotation |
| `rdbms_analyze_runs` (R4) | `id` text, `connection_id` text, `status` text (`pending`/`running`/`succeeded`/`failed`), `options` text (JSON), `created_at` timestamptz, `started_at`, `finished_at` timestamptz null, `error_code`, `error_message` text null, `snapshot_id` text null, `snapshot_version` int null, `active_conn_id` text null (generated column; MySQL, MariaDB, Firebird only) | PK `id`; FK `connection_id` → connections | `(connection_id, created_at desc)`; one active run per connection, see [06](06-analyze-and-annotations.md#analyze-executor-decision-l-2026-12-12) | Delete with connection (its worker is cancelled first) |
| `rdbms_mcp_keys` (R7; roadmap, not in this plan, Decision Z2) | `id` text, `name` text, `secret_hash` text, `created_at` timestamptz, `last_used_at` timestamptz null, `revoked_at` timestamptz null, `connection_allowlist` text (JSON) null, `search_text` text | PK `id` | `created_at` | — |

Full-text columns: on PostgreSQL `search_text` is a generated `tsvector` column with a GIN index; on SQL Server, MySQL, MariaDB and Firebird it is normalized text searched with `LIKE`; on SQLite the text lives in `rdbms_search` ([11](11-system-entity-list-contract.md#full-text-implementation-per-store-provider)).

**Migrations per slice (Decision N, 2026-12-14).** Each slice (or capability within a slice) ships one migration per provider assembly that adds only its own tables and seeds only its own rows. R1 ships no migration (no store tables). The `JobScheduleReconciler` schedules a definition only when its `IJob` type is registered in the running build, so a seeded row without code never fires. The job tables and all four job definitions belong to R4, where the scheduler ships.

| Migration | Slice | Adds | Seeds |
|---|---|---|---|
| `R2_SystemStore` | R2 | `rdbms_settings`, `rdbms_canary`, `rdbms_search` (SQLite) | Settings `defaults.maxPageSize`, `defaults.timeoutSeconds` (the `system.mode` seed is roadmap, Decision Z2) |
| `R3_Connections` | R3 | `rdbms_connections` (without `environment` in release 1, Decision Z2), `rdbms_conn_keys`, `rdbms_connection_conditions` | — |
| `R4_SchemaCatalog` | R4 | `rdbms_snapshots`, `rdbms_annotations`, `rdbms_annot_history`, `rdbms_analyze_runs`; column `rdbms_connections.annotations_version` | Settings `analyze.maxConcurrentRuns`, `analyze.maxTables` |
| `R4_BackgroundJobs` | R4 | `rdbms_job_definitions`, `rdbms_job_runs`, `rdbms_job_overrides` | Jobs `retention-cleanup`, `connection-health-check`, `schema-drift-check`, `analyze-run-stall-reaper` |
| `R7_Mcp` | R7 (roadmap, not in this plan, Decision Z2) | `rdbms_mcp_keys`; when MCP returns, the same migration also adds `rdbms_connections.environment` (default `production`) and seeds `system.mode` (`sandbox`) | — |

```mermaid
erDiagram
  rdbms_connections ||--|| rdbms_conn_keys : "data key"
  rdbms_connections ||--o{ rdbms_connection_conditions : "health"
  rdbms_connections ||--o{ rdbms_job_overrides : "check overrides"
  rdbms_connections ||--o{ rdbms_snapshots : "versions"
  rdbms_connections ||--o{ rdbms_annotations : "notes"
  rdbms_annotations ||--o{ rdbms_annot_history : "versions"
  rdbms_connections ||--o{ rdbms_analyze_runs : "runs"
  rdbms_job_definitions ||--o{ rdbms_job_overrides : "per connection"
  rdbms_job_definitions ||--o{ rdbms_job_runs : "runs"
```

**Deployment:** single instance only in this plan (decision 2026-12-12). Analyze serialization, the job guards, the data-plane cache and the migration lock rely on one process; multi-instance deployment is deferred.

**Settings split.** Bootstrap settings come only from the environment or `system.env`. Runtime settings live in `rdbms_settings`. The generic settings API edits only the keys in the catalog below; the **system mode** (roadmap, Decision Z2) has its own endpoint.

### Settings key catalog

| Key | Type | Default | Validator | Edited through | Slice |
|---|---|---|---|---|---|
| `defaults.maxPageSize` | int | 50 | 1–1,000 | `PUT /system/settings/{key}` | R2 |
| `defaults.timeoutSeconds` | int | 30 | 1–30 | `PUT /system/settings/{key}` | R2 |
| `analyze.maxConcurrentRuns` | int | 2 | 1–8 (global analyze executor cap) | `PUT /system/settings/{key}` | R4 |
| `analyze.maxTables` | int | 2,000 | 1–100,000 (over the cap → run `too-many-tables`) | `PUT /system/settings/{key}` | R4 |
| `system.mode` | `sandbox` \| `production` | `sandbox` | enum | Roadmap, not in this plan (Decision Z2). **Only** `GET`/`PUT /system/mode` with `If-Match`; hidden from the generic list, and `PUT /system/settings/system.mode` returns 404 `setting-not-found` | R7 (roadmap) |

`PUT /system/settings/{key}` requires `If-Match` with the row's `row_version` (428/412) and records `updated_at` and `updated_by`. An unknown key returns 404 `setting-not-found`; a value that fails its validator returns a `ValidationProblem`.

<a id="data-plane-read-cache-nfr-13-decision-l"></a>

## Data-plane read cache (INV-22, decision L)

The data plane keeps serving known connections while the system store is down. One in-process **read-through cache** (single instance, INV-23) holds:

| Entry | Content | Filled | Invalidated |
|---|---|---|---|
| Connection | Decrypted connection string, dialect, capabilities, policy (environment is roadmap, Decision Z2) | First data-plane use | Synchronously by our own `PUT`, `PATCH policy` or `DELETE` of that connection, after commit and before the response |
| Current snapshot | Snapshot model + projections keyed by `(snapshot hash, annotations version)` | First use | Synchronously when an analyze run marks a new current snapshot, and by every annotation write (`PATCH`, `DELETE`, revert) of that connection, because the projection (descriptions, annotation-hidden columns) depends on the annotations version ([R4 story 2](../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md)) |
| MCP key (roadmap, Decision Z2) | Key id, secret hash, revoked flag and connection allowlist, keyed by the secret hash | First MCP call with that key | Synchronously by `DELETE /system/mcp-keys/{id}` (revoke), before the 204 response |
| System mode (roadmap, Decision Z2) | Mode and its `row_version` | First use | Synchronously by `PUT /system/mode`, before the 200 response |

| Situation | Behavior |
|---|---|
| Store up | Read-through: a miss reads the store and fills the entry. Because the gateway is the only writer and invalidates in-process before it answers, a read after a write always sees the write (this replaces the former "no cache" rule for the system mode) |
| Store down, entry cached | `/graphql`, `/odata` and `/api/v1/connect` keep working (MCP execute too, when it returns from the roadmap); advisory condition writes from the data plane are skipped and logged |
| Store down, entry not cached | 503 `store-unavailable` for that request only |
| Restart | The cache is empty; during a store outage nothing can be served until the store returns |

## System mode (decision 2026-12-11)

**Roadmap, not in this plan (Decision Z2, user, 2026-12-14).** The system mode exists only to gate MCP execution: the MCP execute handlers are its only reader, and every other use (the console mode bar, the MCP-executable badge, the health field) is display. It moves to the product roadmap item [MCP agent access](../../../docs/ProductRoadmap.md#mcp-agent-access) with MCP. Release 1 has no `system.mode` setting, no `/api/v1/system/mode` endpoint and no mode bar. The design below is kept unchanged for when MCP returns.

The system mode is one global runtime setting. It decides where MCP may **execute** queries. Learning, validating and writing queries are always allowed. See the rule in [07](07-mcp.md#execution-rule-system-mode--connection-environment).

| Item | Value |
|---|---|
| Key | `rdbms_settings.key = 'system.mode'` |
| Values | `sandbox` (default after the first migration seed) or `production` |
| Owner | Operator, through the control plane or the console header switch ([08](08-bff-and-client.md#system-mode-switch)) |
| Read | MCP execute handlers read it on every call through the [data-plane read cache](#data-plane-read-cache-nfr-13-decision-l), which `PUT /system/mode` invalidates synchronously before it answers, so a change applies to the next call. |
| Endpoint | Only the dedicated `GET`/`PUT /api/v1/system/mode`; the generic settings list hides `system.mode` and `PUT /system/settings/system.mode` returns 404 `setting-not-found` |
| Change record | `rdbms_settings` keeps `updated_at` and `updated_by` (caller kind) for the last change only; a change history is part of Audit, deferred to a later plan (decision 2026-12-12) |
| Security | No IAM in this phase. The tool is installed privately and used by authorized people; hardening is deferred (spine AD-20). |
| No confirmation (Decision Y1) | A switch applies when `PUT` succeeds. There is no confirmation step, typed confirmation or cancel path in the API or the console, in either direction; the optional `reason` is recorded, never required. The MCP execution rule is a policy, not a confirmation |

| Method | Path (control plane) | Purpose |
|---|---|---|
| GET | `/api/v1/system/mode` | Current mode, when it changed and by which caller |
| PUT | `/api/v1/system/mode` | Set the mode. `If-Match` with the setting's ETag is required. |

`PUT /api/v1/system/mode` request and response 200:

```json
{ "mode": "production", "reason": "Run agent checks on ERP prod for invoice cleanup" }
```

```json
{ "mode": "production", "changedAt": "2026-12-11T09:30:00Z", "changedBy": "console",
  "effect": "MCP may execute on sandbox and production connections", "etag": "\"7\"" }
```

Errors: `invalid-system-mode` (400), `if-match-required` (428), `precondition-failed` (412); see the [error-code registry](10-minimal-api-catalog.md#error-code-registry). `GET /api/v1/system/health` also returns `"systemMode": "sandbox"`, so the UI and agents can show it.

## Setup API (control plane)

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/v1/system/health` | Provider, version, migration level, key ring status, config sources |
| GET | `/api/v1/system/store` | Current store (redacted) and the supported providers with their form fields |
| POST | `/api/v1/system/store/test` | Test a candidate store connection |
| PUT | `/api/v1/system/store` | Migrate the candidate store, keep the old file as `system.env.prev`, write `system.env`; returns `restartRequired: true` ([store switch sequence](#store-switch-sequence)) |
| POST | `/api/v1/system/restart` | Graceful restart when running as a Windows service or systemd unit |

`PUT /api/v1/system/store` request:

```json
{ "provider": "postgres",
  "fields": { "host": "10.0.0.9", "port": 5432, "database": "rdbms_gateway", "username": "gw", "password": "s3cret", "sslMode": "Require" } }
```

Response 200:

```json
{ "provider": "postgres", "redactedConnection": "Host=10.0.0.9;Port=5432;Database=rdbms_gateway;Username=gw;Password=***;SSL Mode=Require",
  "migrated": true, "migration": "R4_BackgroundJobs",
  "writtenTo": "/var/lib/beehexa/simple-rdbms/system.env", "previousSavedTo": "/var/lib/beehexa/simple-rdbms/system.env.prev",
  "restartRequired": true, "overriddenByProcessEnv": false }
```

If a process environment variable already sets the provider, the response sets `"overriddenByProcessEnv": true`. The UI then warns that the file change has no effect. The file is written atomically: the gateway writes a temp file, calls fsync, renames the file and sets mode 0600 on Linux. The password goes into the connection string, and that string is encrypted with the purpose `store-connection`.

`GET /api/v1/system/health` (shape of [10 GetHealth](10-minimal-api-catalog.md#control-plane-route-group-apiv1); R1 returns the `gateway` section and `store.state = not-configured`, R2 adds the rest):

```json
{ "gateway": { "version": "1.0.0", "uptimeSeconds": 3600, "startedAt": "2026-12-14T08:00:00Z", "listen": "http://0.0.0.0:5000" },
  "store": { "state": "ready", "provider": "sqlite", "source": "default", "serverVersion": "3.46", "migration": "R4_BackgroundJobs" },
  "keyRing": { "status": "ok", "protector": "linux-machine-secret", "canary": "ok", "unreadableConnections": 0 } }
```

Release 1 returns no `systemMode` field; it returns with the system mode (Decision Z2). `store.state` is `not-configured` (R1), `ready` or `unavailable` (R2); `store.source` is `default`, `system.env` or `env`; `store.migration` is the latest applied migration id.

Error codes (defined in the [error-code registry](10-minimal-api-catalog.md#error-code-registry)): `invalid-system-mode` (400, roadmap with the system mode), `store-test-failed` (422), `store-migration-failed` (422), `setting-not-found` (404), `provider-experimental` (400), `master-key-required` (startup exit), `store-unavailable` (503), `store-connection-unreadable` (health), `credentials-unreadable` (409, per connection).

## Setup wizard UX

```mermaid
flowchart LR
  A[First run: SQLite banner] --> B[Choose store dialect]
  B --> C[Dialect form: SQLite path / host-port-db-user-password / Firebird file + charset]
  C --> D[Test]
  D -->|fail| C
  D -->|ok| F[Save: migrate candidate → system.env, old file kept as system.env.prev]
  F -->|store-migration-failed| C
  F --> G[Restart now or later]
  G --> H[Health check shows new provider]
```

The running gateway keeps using the old store until the restart. If the new store is unreachable after the restart, health shows `store-unavailable` with the retry count, and the wizard page shows the manual rollback steps ([store switch sequence](#store-switch-sequence)).

The dialect form components are shared with the target connection form ([08](08-bff-and-client.md)). The two forms are saved and validated separately.

## Key management and threat model (D12)

| Layer | Rule |
|---|---|
| Key ring location | `{dataDir}/keys`, never inside the store |
| Windows | `ProtectKeysWithDpapi(protectToLocalMachine: true)` |
| Linux host | The key-encryption key comes from HKDF-SHA256 over `/etc/machine-id` and the 32-byte random file `{dataDir}/keys/.secret` (mode 0600, owned by the service user). It is implemented as a custom `IXmlEncryptor`. |
| Container | `/etc/machine-id` is not stable in containers, so the gateway requires `RDBMS_MASTER_KEY_FILE` (a mounted secret) or a certificate. It refuses to start without one unless `RDBMS_DEV_MODE=true`. |
| Envelope | Each connection has a random 256-bit data key, wrapped by Data Protection with the purpose `rdbms.conn-dek.v1` and stored in `rdbms_conn_keys`. The connection string is encrypted with AES-GCM under that data key. Rotation re-wraps the data keys only. |
| Purposes | Separate purposes `rdbms.conn-dek.v1`, `store-connection`, `cursor-hmac` (target-data cursors, [05](05-cursor-pagination.md)) and `rdbms.list-cursor.v1` (system-entity list cursors, [11](11-system-entity-list-contract.md#cursor)), so ciphertext or a signature of one kind cannot be replayed as another. MCP keys use no Data Protection purpose: the gateway stores only the SHA-256 hash of the secret ([07](07-mcp.md#authentication-api-key-until-sso)) |
| Canary | `rdbms_canary` holds a known value, created at startup if missing. Startup verifies it. If that fails, the gateway reports `canary: mismatch`, flags undecryptable connections `credentials-unreadable`, keeps running, and never re-encrypts existing data. |

| Threat | Result |
|---|---|
| Store file or database dump stolen | ❌ Cannot be decrypted: the keys are not in the store |
| Store and `keys/` copied to another Linux host | ❌ A different machine-id derives a different key-encryption key |
| Whole disk image copied on Linux, including `.secret` and machine-id | ⚠️ Can be decrypted. This is a residual risk, mitigated by disk encryption or a TPM later. |
| Container image leaked | ✅ Safe; the master key is a mounted secret |
| Root on the running host | ⚠️ Out of scope |

## Backup and moving to another machine

Decision 2026-12-12: there is **no data-migration guarantee**. The passphrase export/import bundle (Argon2id + AES-256-GCM, former OQ-8) and the store-copy job are out of scope and listed under "Explicitly deferred" in the [spine](../arch-data-gateway.md#explicitly-deferred-decisions).

| Task | Procedure (ops guidance) |
|---|---|
| Backup on the same machine | Back up the store (`rdbms.db` with the SQLite backup API, or stop the service) **and** `keys/` together. A store without its keys is unreadable by design. |
| Restore on the same machine | Restore both; the canary verifies. |
| Move to another machine, or keys lost | Start the gateway on the new machine. Connections show `credentials-unreadable`; the user re-enters each connection string (`PUT /api/v1/connections/{id}`) or re-creates the connection, then re-runs analyze. Annotations stay attached to the connection id. |
| Switch store provider | Run the wizard on an empty target store: test, save (the candidate is migrated and `system.env.prev` is kept), restart ([store switch sequence](#store-switch-sequence)); then re-create connections (no copy job). Roll back by restoring `system.env.prev` and restarting. |

## Notes

- Decision: 2026-12-14 (P1 consolidation). From the R4 and R7 refinements: bootstrap setting `RDBMS_PUBLIC_URL` (public MCP base URL, 07); read-cache entry "MCP key", invalidated by revoke; "Current snapshot" also invalidated by annotation writes; the unused Data Protection purpose `mcp-key` is removed, because MCP keys are stored as SHA-256 hashes and nothing is encrypted or signed for them.
- Decision: 2026-12-14 (Decision P4, user). The `sensitivity` annotation field is removed: data sensitivity and masking are deferred; `hidden` stays.
- Decision: 2026-12-14 (Decision Y1, user). No confirmation step exists when the system mode is switched, in either direction: `PUT /api/v1/system/mode` with a current `If-Match` applies the mode, and the console switch sends it at once. Choosing `production` is the authorization.
- Decision: 2026-12-14 (Decision Y11, architect). The health JSON example now has the [10 GetHealth](10-minimal-api-catalog.md#control-plane-route-group-apiv1) shape (`gateway.version`, `store.state`); "single instance" cites INV-23 (former NFR-10).
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). The system mode section, the `system.mode` setting and seed, the `rdbms_connections.environment` column, the `rdbms_mcp_keys` table and `R7_Mcp` migration, `RDBMS_PUBLIC_URL`, the MCP key and system mode read-cache entries, the `mcp` caller kind, the `/mcp` route and the health `systemMode` field are marked roadmap (MCP agent access), kept unchanged for when MCP returns; ingress exposes no gateway path in release 1. Store providers (Decision Z3): release 1 keeps SQLite, PostgreSQL and SQL Server verified and Firebird flagged (verified in slice U9); `mysql` and `mariadb` are roadmap with their dialect packs, because their only justification was the per-dialect store list of D10.
