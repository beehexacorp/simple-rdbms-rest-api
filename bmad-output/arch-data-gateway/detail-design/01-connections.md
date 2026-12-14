# 01 — Connections

**Answer first.** A connection stores an explicit dialect, an encrypted connection string, the detected server version, capabilities, and a policy (page cap, timeout, writes, count); every write is limited to 1,000 rows by a core constant, not by the policy ([write limit](#write-limit-and-policy-limits-decision-p5)). Release 1 accepts PostgreSQL (the reference dialect, slice U3) and Firebird (slice U9) (Decision Z3); the other dialects, SQL Server 2008 included ([SQL Server 2008](#sql-server-2008-decision-n1-2026-12-14)), keep their designs here and arrive with their roadmap packs. The connection **environment** (`sandbox` or `production`) is roadmap with MCP (Decision Z2): its only consumer was the MCP execution rule. `POST /api/v1/connect` only tests connectivity and returns a categorized failure reason. `/api/v1/connections` is CRUD; create only saves. Analyze is a separate call; the gateway never chains them (decision 2026-12-12). The string is parsed with the driver's `DbConnectionStringBuilder`, unknown keys are rejected, secrets are encrypted with a machine-bound envelope and redacted on every read. Connections live in the **system store** ([00](00-system-store-and-bootstrap.md)); CRUD is in the control-plane route group, `/api/v1/connect` in the data-plane route group, both on the one gateway port. Basis: D10, D12, D13 and connection ideas in [ideas.md](../../brainstorm-data-gateway/ideas.md); AD-6, AD-13, AD-17, AD-18 in the [spine] (AD-14 and AD-20 are roadmap)(../arch-data-gateway.md).

## Data model (system store table `rdbms_connections`)

Types, keys, indexes and cascades of every store table are defined once in the [authoritative data model](00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12); this table explains what the connection columns mean.

| Table.column | Type | Note |
|---|---|---|
| `connections.id` | ULID string(26) | PK (provider-neutral, 00) |
| `connections.name` | text, unique | Display name |
| `connections.dialect` | text | Release 1: `postgresql` (reference), `firebird` (Decision Z3). Roadmap values, accepted only when their pack ships: `sqlanywhere`, `mysql`, `mariadb`, `sqlserver`; `oracle` is set aside — explicit, never guessed; a server of the other MySQL family → 422 `server-dialect-mismatch` (roadmap with the MySQL and MariaDB packs) |
| `connections.connection_string_protected` | text | AES-GCM ciphertext under the per-connection data key |
| `rdbms_conn_keys.wrapped_dek` | text | Data key wrapped by the machine-bound key ring, purpose `rdbms.conn-dek.v1` |
| `connections.redacted_preview` | text | Safe display string |
| `connections.server_version` | text | From last test, e.g. `10.50.6000` |
| `connections.capabilities` | JSON as text | See below |
| `connections.environment` | text, `sandbox` or `production`, default `production` | **Roadmap, not in this plan (Decision Z2):** not in the release-1 `R3_Connections` migration; it returns with MCP. Set by the user. With the system mode it decides MCP execution ([07](07-mcp.md#execution-rule-system-mode--connection-environment)). The default is the safer value, so a new connection is never executable by MCP while the system is in sandbox mode. Changing it needs no confirmation in the API or the console: marking a connection `production` is the authorization (Decision Y1); the console may show an environment badge, which never blocks. |
| `connections.policy` | JSON as text | `maxPageSize`, `timeoutSeconds`, `allowWrites`, `allowCount` ([policy limits](#write-limit-and-policy-limits-decision-p5)) |
| `connections.tags` | JSON array as text | Free tags |
| `connections.health` | text | Derived summary `healthy`, `degraded`, `failing`, `unknown`; recomputed whenever a condition row is written; stored only so the list can filter by health ([11](11-system-entity-list-contract.md)) |
| `connections.last_connected_at` | timestamptz, nullable | Finish time of the last successful contact (succeeded analyze run, successful retest or health check); shown as "last connected" in list and detail |
| `connections.annotations_version` | int, default 0 (added by R4, former S2) | ETag of the annotation set ([06](06-analyze-and-annotations.md#annotations-model)) |
| `connections.created_at`, `updated_at`, `row_version` | | Optimistic concurrency (`If-Match`) |

Capabilities object:

```json
{ "limitStyle": "top", "seekStyle": "or-expanded", "supportsReturning": false,
  "supportsOutputClause": true, "supportsNullsOrdering": false, "nullsSortLow": true,
  "identifierQuote": "[]", "parameterPrefix": "@", "maxParameters": 2100 }
```

The example shows the SQL Server values (roadmap pack); release 1 produces the PostgreSQL and Firebird values of [Capabilities detection](#capabilities-detection). `limitStyle` is `limit`, `top`, `fetch-first`, `rownum` or `first`. `seekStyle` is `row-value` (PostgreSQL only) or `or-expanded` ([05](05-cursor-pagination.md#per-dialect-seek-form)). `maxParameters` values are Assumptions to verify per driver (SQL Server 2100 is a known engine limit but not cited in our inputs).

## Connection health conditions (decision 2026-12-12)

Health replaces the single `status` column. It is **advisory display only**: no endpoint, MCP tool or guard reads it to allow or refuse an operation; every operation fails on its own real error (for example 409 `credentials-unreadable` only when decryption actually fails). Research: [digest r4-1](../../research-data-gateway/digests/connection-health-r4-1.md) (Kubernetes conditions, Fivetran setup/sync states + tasks, Airbyte schema change detection, Azure Resource Health).

Table `rdbms_connection_conditions` (EF migration `R3_Connections`; PK `connection_id, type`; cascade delete; [data model](00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12)). A missing row means `unknown`.

| Column | Type | UI decision it serves |
|---|---|---|
| `type` | text | Which badge and which action button |
| `status` | `true`, `false`, `unknown` | Badge colour and overall health |
| `reason` | text, code from the [error-code registry](10-minimal-api-catalog.md#error-code-registry) | Why, and which recommended action |
| `message` | text | Human detail shown in the tooltip/drawer |
| `last_transition_at` | timestamptz | "Failing since …" |
| `last_checked_at` | timestamptz | "Checked 3 days ago" (staleness is shown as age; never stored as a state. Background checks write it per [12](12-background-jobs.md); age over 2× the interval displays `unknown/check-stale`) |
| `run_id` | ULID, nullable | `Analyzed` only: the analyze run that set the condition, so **View run** opens it (`runId` in the DTO) |
| `snapshot_id` | ULID, nullable | `SchemaCurrent` only: the snapshot the status describes; a drift write for a snapshot that is no longer current is ignored |

| Condition | `true` means | `false` reasons | `unknown` reasons | Set by | Recommended action |
|---|---|---|---|---|---|
| `CredentialsReadable` | Data key unwraps | `credentials-unreadable` | — | Startup canary/decrypt check; any decrypt attempt; `PUT` with a new string sets `true` | Re-enter credentials (opens edit with connection string) |
| `Reachable` | Last contact succeeded | `connect-network-unreachable`, `connect-timeout`, `connect-auth-failed`, `connect-tls-failed`, `connect-database-not-found`, `server-version-unsupported`, `connect-driver-error` | `never-tested` (after create or `PUT` with a new string) | `POST /connections/{id}/test`; analyze run (any outcome that opened a connection, or a connect-code failure); data-plane query that fails with a connect code, or succeeds while the row is `false` (written on transition only, single instance in-memory compare) | Retest; for auth/TLS/database codes also Edit connection |
| `Analyzed` | Latest run succeeded | Latest run's `error.code` (`interrupted-by-restart`, `too-many-tables`, `statement-timeout`, `introspection-permission-denied`, a connect code) | `never-analyzed`, `analyze-running` | Analyze run insert (→ `analyze-running`) and finish; startup interruption sweep | Run analyze / View run (message names the snapshot still in use) |
| `SchemaCurrent` | Snapshot matches the database as last observed | `schema-drift` (data-plane driver reported a missing table or column) | `never-analyzed` | Succeeded run sets `true` (its hash and diff against the previous snapshot are in the run result); data-plane `schema-drift` sets `false` | Re-analyze (Refresh schema) |
| `AnnotationsValid` | No annotation refers to a missing table or column | `annotations-orphaned` (message: count) | `never-analyzed` | Succeeded run (from `orphanedAnnotations`); annotation PATCH/DELETE/revert recomputes against the current snapshot | Review annotations (opens the orphaned list) |

**Overall health (deterministic precedence, first match wins):**

1. `failing` — `CredentialsReadable = false` or `Reachable = false`.
2. `degraded` — `Analyzed = false`, `SchemaCurrent = false` or `AnnotationsValid = false`.
3. `unknown` — `Reachable` or `Analyzed` is `unknown` (never tested, never analyzed, or analyze running).
4. `healthy` — otherwise.

The primary action shown in the list is the action of the first non-`true` condition in table order above.

Background jobs (decision J) are additional writers: `connection-health-check` → `Reachable`, `schema-drift-check` → `SchemaCurrent=false/schema-fingerprint-mismatch`, `analyze-run-stall-reaper` → `Analyzed=false/analyze-run-stalled`. Rules and staleness: [12](12-background-jobs.md#conditions-updated-and-staleness).

**Write rule for every writer (decision L).** A condition is written with `UPDATE … WHERE last_checked_at IS NULL OR last_checked_at < @startedAt` (the time this check began), and `health` is recomputed in the same transaction, so an older result never overwrites a newer one and `health` never disagrees with its conditions.

| Event | Conditions written |
|---|---|
| Create | `Reachable=unknown/never-tested`, `Analyzed`, `SchemaCurrent`, `AnnotationsValid` = `unknown/never-analyzed`, `CredentialsReadable=true` |
| `PUT` with a new connection string | `CredentialsReadable=true`, `Reachable=unknown/never-tested`; schema conditions unchanged until the next analyze |
| Startup decrypt check fails | `CredentialsReadable=false/credentials-unreadable` |
| Retest ok / connect-code failure | `Reachable` true / false with that code; ok also sets `last_connected_at` |
| Analyze run starts | `Analyzed=unknown/analyze-running` |
| Analyze run succeeded | `Reachable=true`, `Analyzed=true`, `SchemaCurrent=true`, `AnnotationsValid` from `orphanedAnnotations`; `last_connected_at` = finish time |
| Analyze run failed | `Analyzed=false/<code>`; a connect code also sets `Reachable=false/<code>` |
| Data-plane `schema-drift` | `SchemaCurrent=false/schema-drift` (message names the object) |

## Encryption (machine-bound envelope)

| Step | Rule |
|---|---|
| Key ring | `{dataDir}/keys`, outside the store; DPAPI LocalMachine on Windows, machine-id + 0600 secret on Linux, mounted master key in containers ([00](00-system-store-and-bootstrap.md)) |
| Data key | Random 256-bit per connection; wrapped by `IDataProtector` purpose `rdbms.conn-dek.v1` |
| Ciphertext | AES-GCM over the canonical connection string, AAD = connection id (blocks swapping ciphertexts between rows) |
| Rotation | Re-wrap data keys only; ciphertexts unchanged |
| Decrypt | Only in the data plane pool lookup and `/test`; never logged (decrypt audit deferred with Audit, decision 2026-12-12) |
| Theft | Store copy alone cannot be decrypted on another machine (D12) |
| Move | No migration guarantee: on another machine the connection becomes `credentials-unreadable` and the user re-enters it (decision 2026-12-12) |

## Parsing and redaction per driver

| Dialect | Builder | Required keys | Secret keys redacted | Forced settings | Status |
|---|---|---|---|---|---|
| postgresql | `NpgsqlConnectionStringBuilder` | Host, Database, Username | Password, `Include Error Detail` forced false | `Persist Security Info=false` | ✅ defaults from [web-r2-1.md](../../research-data-gateway/digests/web-r2-1.md) C17; parse, forced settings and detection in the [PostgreSQL design](dialects/postgresql.md#connect--parse-forced-settings-and-detection) |
| firebird | `FbConnectionStringBuilder` | DataSource/Database, User | Password, `crypt key` | `Connection Timeout=10`, `Application Name=beehexa.rdbms.gateway`, `Dialect=3`; `Charset` kept when given (UTF8, or NONE for SQL Account databases), else UTF8. Allowlist: `data source`, `port number`, `initial catalog`, `user id`, `password`, `role name`, `character set`, `dialect` (3 only), `pooling`, `min pool size`, `max pool size`, `connection lifetime`, `packet size`, `fetch size`, `wire crypt`, `compression`, `crypt key`; rejected: `server type` (embedded), `client library`, `no db triggers`, `no garbage collect`, `records affected`, `enlist`, `cache pages`, `isolation level`, `command timeout`, `parallel workers` | ✅ [Connect to Firebird](../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/story-connect-firebird.md) ([Firebird design](dialects/firebird.md#connect)) |
| sqlanywhere (roadmap, Decision Z3) | Driver modes: provider `Sap.Data.SQLAnywhere.Core.v2.1` (`SAConnectionStringBuilder`; Windows, loaded from `RDBMS_SQLANYWHERE_CLIENT_DIR`), or ODBC (`OdbcConnectionStringBuilder`, driver `SQL Anywhere 17`, `libdbodbc17_r.so` on Linux, `RDBMS_SQLANYWHERE_CLIENT_DIR=odbc`) | Host (or ServerName), DatabaseName (DBN), UserID (UID) | Password (PWD) | `AppInfo=beehexa.rdbms.gateway`, `ConnectionName=beehexa.rdbms.gateway`; provider mode `Connection Timeout=10`, ODBC mode `Driver=SQL Anywhere 17` with the 10 s connect token. Allowlist: `Host`, `ServerName`, `DatabaseName`, `UserID`, `Password`, `Encryption`, `Charset`, `Compress`, `LivenessTimeout`, `IdleTimeout`, `Pooling`, `Max Pool Size`, `Min Pool Size`; rejected: `InitString` (runs SQL on connect), server-start and file keys (`StartLine`, `DatabaseFile`, `DatabaseSwitches`, `AutoStart`, `AutoStop`, `ForceStart`, `LogFile`, `DatabaseKey`), DSN keys (`DataSourceName`, `FileDataSourceName`), `Integrated`, `Kerberos`, `Elevate`, `EncryptedPassword`, `NewPassword`, `Driver`, `LINKS` | ✅ [Connect to SAP SQL Anywhere](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-connect-sql-anywhere.md) ([SQL Anywhere design](dialects/sql-anywhere.md#connect)) |
| mysql (roadmap, Decision Z3) | Generic `DbConnectionStringBuilder` for the allowlist check, then `MySqlConnectionStringBuilder` (MySqlConnector) | Server, Database, User ID | Password/pwd | 11 forced settings: `AllowUserVariables=false`, `AllowLoadLocalInfile=false`, `ConnectionTimeout=10`, `ApplicationName=beehexa.rdbms.gateway`, `GuidFormat=None`, `TreatTinyAsBoolean=true`, `UseAffectedRows=false`, `ConnectionReset=true`, `AllowZeroDateTime=false`, `ConvertZeroDateTime=false`, `DateTimeKind=Unspecified`; `No Backslash Escapes` set from the detected `sql_mode` by `IConnectionProvider.Complete` (Decision M4). `Logging` is not a MySqlConnector key and is rejected as unknown | ✅ [MySQL design](dialects/mysql.md#connect--parse-forced-settings-and-detection) |
| mariadb (roadmap, Decision Z3) | Same as MySQL (MySqlConnector) | Server, Database, User ID | Password/pwd | Same as MySQL | ✅ same builder as MySQL (Decision N2) |
| sqlserver (roadmap, Decision Z3) | `SqlConnectionStringBuilder` | Data Source, Initial Catalog | Password | Keep user `Encrypt`/`TrustServerCertificate`; 8.0.0 defaults to `Encrypt=Mandatory` (C14); `Pool Blocking Period=NeverBlock` forced (decision L) | ✅ 2012+ and 2008 |
| oracle (set aside, Decisions O1 and Z3) | `OracleConnectionStringBuilder` | Data Source, User Id | Password | `Persist Security Info=false` | ⏸️ ignored for now (Decision O1) |

Algorithm:

1. Build the dialect's builder from the input. A parse failure → 400 `connection-string-invalid`.
2. Compare keys against an allowlist per dialect. Unknown or banned keys (e.g. MySQL `Logging`, which MySqlConnector does not define, or integrated security on a Linux host) → 400 `connection-string-key-not-allowed` with the key names only.
3. Apply forced settings. Set `Application Name` to `beehexa.rdbms.gateway` where supported, and the connect (open) timeout to **10 s** on every dialect (decision L: below the 15 s health-check job timeout; the 30 s command timeout is separate).
4. Canonicalize (builder `ConnectionString` output) so pools are shared.
5. Redaction: copy the builder, replace every secret key value with `***`, store as `redacted_preview`.

The API never returns the protected or decrypted string. `PUT` without a password keeps the stored one (merge by key).

## Drivers (decision 2026-12-12: latest supported on .NET 10)

Data-plane SQL runs through raw ADO.NET in the core `CommandExecutor` (Decision P2; Dapper is not used) over these ADO.NET drivers (latest on NuGet 2026-12-12 that support `net10.0` or `netstandard2.1`). Each dialect targets its **latest server version first**. Rows are in plan order (Decision Z3, 2026-12-14): PostgreSQL (reference) and Firebird are release 1; the rows marked roadmap follow in roadmap order and Oracle is set aside. The connect story for each is the Connect story of its dialect pack epic (Decision P1; e.g. [Connect to Firebird](../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/story-connect-firebird.md)), behind the dialect-neutral connect endpoint of [R3](../../initiative-data-gateway/tickets/epic-gw-r3-connections/epic-gw-r3-connections.md).

| Dialect | Driver | Latest server targeted first | Minimum accepted |
|---|---|---|---|
| postgresql | Npgsql 10.0.4 (same major as the EF store provider; one Npgsql per process) | PostgreSQL 19 first acceptance target (Decision P3); 18 and 12 supported variants | 12 (Decision P3) |
| firebird | FirebirdSql.Data.FirebirdClient 10.3.4 (11.0 is alpha) | Firebird 5.0 | 3.0 (`FETCH FIRST`) |
| sqlanywhere (roadmap, Decision Z3) | SAP SQL Anywhere 17 .NET Core provider `Sap.Data.SQLAnywhere.Core.v2.1`, shipped with the SQL Anywhere 17 client (not on NuGet), loaded through `DbProviderFactories` from `RDBMS_SQLANYWHERE_CLIENT_DIR`; `odbc` fallback through `System.Data.Odbc`. Absent → 422 `driver-not-installed`, other dialects unaffected | SQL Anywhere 17 | 17 |
| mysql (roadmap, Decision Z3) | MySqlConnector 3.0.0 (MIT); MySql.Data rejected (GPL-2.0 with the FOSS exception) | MySQL 9.7 LTS, then 8.4 LTS and the 26.x Innovation releases | 8.0.19 (upsert row alias) |
| mariadb (roadmap, Decision Z3) | MySqlConnector 3.0.0 (supports MariaDB) | MariaDB 12.3 LTS (`UPDATE … RETURNING` from 13.0) | 10.5 (`INSERT/DELETE … RETURNING`); 10.5 left community support on 2025-06-24 but stays the minimum (no user decision to raise it) |
| sqlserver (roadmap, Decision Z3) | Microsoft.Data.SqlClient 8.0.0 | SQL Server 2025 | 2008 (major 10, `serverGeneration=2008`; see [SQL Server 2008](#sql-server-2008-decision-n1-2026-12-14)) |
| oracle (set aside, Decisions O1 and Z3) | Oracle.ManagedDataAccess.Core 23.26.401 | Oracle AI Database 26ai | 12c (`FETCH FIRST`) |

Testing (Decision N4, 2026-12-14): builders, detection and error classifiers are unit-tested with mocked drivers from each driver's documentation; real-server tests are designated and opt-in ([spine testing policy](../arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).

## List search, filter and pagination

`GET /api/v1/connections` follows the system-entity list contract in [11](11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity): `q` full-text over name, tags, dialect and the redacted host and database; advanced filter on `dialect`, `tags`, `health`, condition `reason`, `serverVersion`, `createdAt`, `lastConnectedAt`; cursor pagination. The `environment` filter field is roadmap with the environment (Decision Z2).

## Capabilities detection

| Dialect | Version query | Capability rules |
|---|---|---|
| postgresql | `SHOW server_version` | PostgreSQL 19 first; `LIMIT`, row-value seek, `RETURNING`, `NULLS FIRST/LAST`; `identifierQuote` `""` (open and close); `maxParameters=65535`; `identityOverride=overriding-system-value` |
| firebird | `SELECT RDB$GET_CONTEXT('SYSTEM', 'ENGINE_VERSION') AS ENGINE_VERSION, MON$SQL_DIALECT AS SQL_DIALECT FROM MON$DATABASE`; SQL dialect 1 or 2 → 422 `server-dialect-mismatch` ("Firebird SQL dialect 1 is not supported; dialect 3 required") | Firebird 5.0 first; `limitStyle=fetch-first` (`FETCH FIRST n ROWS ONLY`); OR-expanded seek; `RETURNING` (`returningRows=single` on 3.x/4.x, `multiple` on 5.0+; `returningOn` all three); explicit `NULLS FIRST/LAST`, NULLs sort low; `identifierQuote` `""` (open and close); `maxParameters=2100`; `identityOverride=none` on 3.x, `overriding-system-value` on 4.0+ ([Firebird design](dialects/firebird.md#connect)) |
| sqlanywhere (roadmap, Decision Z3) | `SELECT PROPERTY('ProductVersion')`; major < 17 → `server-version-unsupported` | `limitStyle=top` (`SELECT TOP n`; `START AT` never used, keyset only); OR-expanded seek (row-value range comparison not documented as a search condition); no `RETURNING` (re-select by PK); NULLs sort low, `CASE` NULL sort key (`supportsNullsOrdering=false`); `identifierQuote` `""`; positional `?` parameters (`parameterPrefix=?`, `bindByName=false`); `identityOverride=none`; `maxLikePatternBytes=126` |
| mysql (roadmap, Decision Z3) | `SELECT VERSION()` (must not contain `MariaDB`, else 422 `server-dialect-mismatch`) | `LIMIT`; OR-expanded seek; no `RETURNING` (re-select by PK); NULL sorts low ([dab-and-keyset-r3-1.md](../../research-data-gateway/digests/dab-and-keyset-r3-1.md) K8) |
| mariadb (roadmap, Decision Z3) | `SELECT VERSION()` (must contain `MariaDB`, else 422 `server-dialect-mismatch`) | `limitStyle=limit`; OR-expanded seek; `returningOn=["insert","delete"]` (10.5+), plus `"update"` from 13.0; sequences (10.3+); `JSON` is a `LONGTEXT` alias with a `JSON_VALID` check; NULL sorts low; backtick quoting ([MariaDB design](dialects/mariadb.md#differences-from-mysql-moved-from-02)) |
| sqlserver (roadmap, Decision Z3) | `SELECT SERVERPROPERTY('ProductVersion')` | Major ≥ 11 → `serverGeneration=2012+`; major 10 → 422 `server-version-unsupported` until the [SQL Server 2008 Connect story](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/tickets/story-connect-sql-server-2008.md) ships, then `serverGeneration=2008` with `disallowedFunctions` and `serverNotice=end-of-support` (Decision Y10); < 10 → 422 `server-version-unsupported`; `limitStyle=top`; OR-expanded seek; returned rows through `OUTPUT … INTO @out` (never plain `OUTPUT`); upsert = `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` then `INSERT … SELECT … WHERE NOT EXISTS`, no `MERGE`; `maxParameters=2098` (2,100 minus the 2 parameters of `sp_executesql`; Microsoft "Maximum capacity specifications for SQL Server" and EF Core `SqlServerModificationCommandBatch`); `identityOverride=identity-insert` (`SET IDENTITY_INSERT … ON/OFF`); `COUNT_BIG(*)` |
| oracle (set aside, Decisions O1 and Z3) | `OracleConnection.ServerVersion` | Oracle AI Database 26ai first (23.26 line, matching ODP.NET 23.26.401); 12c minimum; `FETCH FIRST`; OR-expanded seek (ORA-01796); `BindByName=true` |

Capability fields added on 2026-12-14 (Decision N2): `serverGeneration` (SQL Server `2012+` or `2008`), `serverNotice` (advisory, e.g. `end-of-support`; never blocks), `returningOn` (statement kinds that support `RETURNING`), `disallowedFunctions` (functions the compiler must never emit for this server).

Capability fields added on 2026-12-14 (P1 consolidation and Decision P3) by [core story 1](../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md): `identityOverride` (`none`, `overriding-system-value`, `identity-insert`; kebab-case like every capability enum value, see [JSON naming](#connect-endpoint-contract); how a supplied identity value is written), and `maxLikePatternBytes` (null, or SQL Anywhere 126). Default `maxParameters` is 2,100 unless the row above says otherwise. Each pack also checks and fixes its own values in its Connect story.

Capability fields added on 2026-12-14 by [core story 1](../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md): `returningRows` (`none`, `single`, `multiple`; Firebird 3/4 return one row, 5+ several) and `upsertMatchesAnyUniqueKey` (`true` on MySQL and MariaDB, whose `ON DUPLICATE KEY UPDATE` matches any unique key; drives `upsert-ambiguous-key`). Defaults: `none` and `false`.

<a id="policy-limits-decision-p4"></a>

## Write limit and policy limits (Decision P5)

Each connection carries one policy object. The validator and the executor read it on every request ([02](02-query-ir-and-dialects.md#validator-rules), [13](13-core-pipeline-and-dialect-packs.md#neutral-contracts)).

| Field | Default | Allowed range | Enforced by | Over the limit |
|---|---|---|---|---|
| `maxPageSize` | 50 | 1–1,000 | Validator | 400 `page-size-exceeded`, never clamped |
| `timeoutSeconds` | 30 | 1–30 | Executor | 504 `statement-timeout` |
| `allowWrites` | false | — | Validator | 403 `writes-disabled` |
| `allowCount` | false | — | Validator | 400 `count-disabled` |
**Write limit (Decision P5, supersedes the P4 write caps).** Every database write (insert, update, delete, upsert) is limited to 1,000 rows by one fixed core constant, `Limits.MaxWriteRows = 1000` ([13 Notes](13-core-pipeline-and-dialect-packs.md#notes)). It is not a policy field, so `PATCH /api/v1/connections/{id}/policy` has no write-cap fields to set.

| Write | Enforced by | Over the limit |
|---|---|---|
| Insert with more than 1,000 rows | Validator, before any SQL is generated | 400 `write-limit-exceeded` with extensions `limit` (1,000) and `affected` (the number of rows in the request) |
| Update, delete or upsert that affects more than 1,000 rows | Executor, inside the write transaction, on the affected-row count after its normalization (upsert counts 1 per row) | Rollback, then 400 `write-limit-exceeded` with extensions `limit` (1,000) and `affected` (the count the database reported) |

A dry run (`X-Dry-Run: true`) never reaches the executor, so it reports nothing about affected rows; the insert row check still runs, because it is a validator rule. The MCP mutate tools (roadmap, Decision Z2) use the same pipeline and the same limit ([07](07-mcp.md)). Per-connection write caps and any hard ceiling are deferred ([spine deferred decisions](../arch-data-gateway.md#explicitly-deferred-decisions)).

## SQL Server 2008 (Decision N1, 2026-12-14)

**Roadmap, not in this plan (Decision Z3, user, 2026-12-14).** SQL Server 2008 / 2008 R2 is the last item of the [further dialect adapters](../../../docs/ProductRoadmap.md#further-dialect-adapters) roadmap; this section is kept unchanged for when its pack is scheduled.

SQL Server 2008 and 2008 R2 (major 10) are supported; the 2026-12-11 parking (SP-1) is superseded. Story: [Connect to SQL Server 2008 and 2008 R2](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/tickets/story-connect-sql-server-2008.md) (former R3.1 story 6, Decision P1); analyze, reads and writes in the [SQL Server 2008 / 2008 R2 dialect epic](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/epic-gw-dialect-sql-server-2008.md) (Decision O3). It is the last roadmap dialect (Decision Z3).

| Item | Rule |
|---|---|
| Detection | Until this Connect story ships, the SQL Server 2012+ pack answers major 10 with 422 `server-version-unsupported` ("SQL Server 2012 or later is required"); from then on major 10 routes to the 2008 variant (`SyntaxFor` → `V2008`) (Decision Y10). Major 10 → `serverGeneration=2008`, `serverNotice=end-of-support` (extended support ended 2019-07-09), shown as ⚠️ `End of support`; never blocks |
| Compiler | `TOP (n)` and OR-expanded seek; never `OFFSET/FETCH`, `IIF`, `CONCAT`, `TRY_CONVERT`, `FORMAT`, `THROW` (`disallowedFunctions`); the same upsert and returned-row forms as 2012+ (`UPDATE … WITH (UPDLOCK, SERIALIZABLE)` + `INSERT … SELECT … WHERE NOT EXISTS`, `OUTPUT … INTO @out`); no `MERGE` |
| Types | `date`, `time`, `datetime2`, `datetimeoffset` exist on 2008; no sequences |
| TLS | Needs the TLS 1.2 update (2008 SP4 build 10.0.6547.0, 2008 R2 SP3 build 10.50.6542.0). `Encrypt=false` does not avoid it, because the login packet is always encrypted ([digest](../../research-data-gateway/digests/dialect-sql-server-2008.md) D4, D5, D8). A handshake failure → `connect-tls-failed` with the one shared SQL Server hint of the [failure table](#categorized-connect-failures); the major version is unknown when the handshake fails, so the hint is not chosen by version |
| Driver | SqlClient 8.0.0 is the default. The handshake matrix SqlClient 8.0.0 × `Encrypt=Mandatory|Optional` × `TrustServerCertificate=true|false` is claim RD-SS08-1 in the [Real-DB claims list](../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md). SqlClient 7.1.x and 6.1.x are tried only when 8.0.0 cannot connect; the fallback is then to pin the newest working SqlClient line for the whole host (one SqlClient per process), recorded in the spine |
| Test environment | Provided by DevOps when the user designates the test; no SQL Server 2008 environment exists today, and the plan never blocks on one ([testing policy](../arch-data-gateway.md#testing-policy-decisions-n4-and-o2)) |

## API contract

Decision 2026-12-12 (supersedes the auto-trigger of Decision B): **each endpoint does one thing; there is no server-side chaining.** `/api/v1/connect` only tests, `POST /api/v1/connections` only saves, `/api/v1/analyze` only analyzes. The console orchestrates them ([08](08-bff-and-client.md#connect-flow-client-side-orchestration)).

| Method | Path | Purpose |
|---|---|---|
| POST | `/api/v1/connect` (data plane) | Test connectivity of `{dialect, connectionString}`; return version and capabilities, or a categorized failure. Saves nothing, starts nothing |
| GET | `/api/v1/connections` (control plane, and all rows below) | List (redacted) |
| GET | `/api/v1/connections/{id}` | One (redacted) |
| POST | `/api/v1/connections` | Save: parse, allowlist, open once with the connect budgets, `DetectAsync`, `IConnectionProvider.Complete`, then encrypt and insert the **completed** string with `server_version` and `capabilities` (Decision Y9), conditions `unknown` (`never-tested`, `never-analyzed`). A failed open or detect returns the same categorized 422 code as `/connect` and stores nothing. No analyze |
| PUT | `/api/v1/connections/{id}` | Replace (with `If-Match`); a new connection string is completed and stored like `POST` (Decision Y9), gets a new data key and sets `CredentialsReadable=true`, `Reachable=unknown` |
| DELETE | `/api/v1/connections/{id}` | Delete with its snapshots and annotations |
| POST | `/api/v1/connections/{id}/test` | Test a stored connection; updates the `Reachable` condition and, on success, `lastConnectedAt`; same categorized failures |
| PATCH | `/api/v1/connections/{id}/environment` | Roadmap, not in this plan (Decision Z2). `{ "environment": "sandbox" }` or `"production"`; applies at once, no confirmation (Decision Y1) |
| PATCH | `/api/v1/connections/{id}/policy` | Update limits ([policy limits](#write-limit-and-policy-limits-decision-p5)). In this phase the policy is changed only through this API; the console policy form is deferred (Decision Y8) |

`POST /api/v1/connect` request:

```json
{ "dialect": "postgresql",
  "connectionString": "Host=10.0.0.5;Port=5432;Database=sales;Username=gw;Password=s3cret;SSL Mode=Require" }
```

Response 200:

```json
{ "ok": true, "dialect": "postgresql", "serverVersion": "19.0",
  "capabilities": { "limitStyle": "limit", "seekStyle": "row-value", "identifierQuote": "\"\"", "parameterPrefix": "@" },
  "redactedConnectionString": "Host=10.0.0.5;Port=5432;Database=sales;Username=gw;Password=***;SSL Mode=Require",
  "durationMs": 182 }
```

### Connect endpoint contract

Moved on 2026-12-14 from [R3 story 1](../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md) (second-spec clean-up; content unchanged). The story keeps the requirements and acceptance cases; this section is the contract the endpoint implements.

```csharp
// Beehexa.Rdbms.Gateway/Features/ConnectionManagement/TestConnectionString/
public sealed record TestConnectionRequest(string? Dialect, string? ConnectionString);
public sealed record ConnectResultDto(bool Ok, string Dialect, string ServerVersion, Capabilities Capabilities,
    string RedactedConnectionString, long DurationMs);
public sealed class TestConnectionHandler(IDialectRegistry registry, TimeProvider time, ILogger<TestConnectionHandler> log)
{
    public Task<Result<ConnectResultDto>> Handle(TestConnectionRequest request, CancellationToken ct);
}
// Endpoint: MapPost("/connect") in the data-plane route group under /api/v1
// Results<Ok<ConnectResultDto>, ValidationProblem, ProblemHttpResult>
```

| Item | Contract |
|---|---|
| Route | `POST /api/v1/connect` (data plane); BFF `POST /proxy/rdbms/v1/connect` ([08 BFF](08-bff-and-client.md#bff-configuration)) |
| Request | `{ "dialect": "firebird", "connectionString": "DataSource=fb;Database=ACC.FDB;User=SYSDBA;Password=s3cret" }`, `Content-Type: application/json`, body ≤ 256 KB ([10 common rules](10-minimal-api-catalog.md#common-rules)) |
| Response 200 | `{ "ok": true, "dialect": "firebird", "serverVersion": "5.0.1", "capabilities": { "limitStyle": "fetch-first", "seekStyle": "or-expanded", … }, "redactedConnectionString": "…Password=***…", "durationMs": 182 }` |
| JSON naming | camelCase properties; enum values kebab-case lower (`JsonStringEnumConverter(JsonNamingPolicy.KebabCaseLower)`), so `LimitStyle.FetchFirst` → `"fetch-first"` and `SeekStyle.OrExpanded` → `"or-expanded"` ([capabilities](#data-model-system-store-table-rdbms_connections)) |
| Failure 400 / 422 | `application/problem+json`: `type` `https://errors.beehexa.com/rdbms/<code>`, `title`, `status`, `code`, safe `detail`, `providerErrorNumber` (from `GatewayError.Extensions` when the pack sets it), `traceId`; `keys` only for `connection-string-key-not-allowed` |
| Budgets | Open: the pack's forced 10 s driver connect timeout plus a 10 s `TimeProvider` budget token; `DetectAsync`: a 30 s budget token; either expiry answers `connect-timeout` |
| Open classification | The same order as the [13a Open row](13-core-pipeline-contracts.md#open-and-statement-classification): request token cancelled → rethrow (no retry, no `ClearPool`); `DbException` → the pack's `Errors.Map`; `OperationCanceledException` while the request is alive → `connect-timeout`; any other exception → `Errors.MapOther(e, ErrorPhase.Connect)`, else `connect-driver-error`. `/connect` and `POST /connections/{id}/test` open through this contract, not through `CommandExecutor`, because they add `DetectAsync`, `Complete` (connect only) and the one retry (architect r16, 2026-12-14) |
| Retry | Only after `connect-network-unreachable`, `connect-timeout` or `connect-tls-failed`: `IConnectionProvider.ClearPool(connection)`, dispose, one retry with a new connection and new budgets ([pooling](#pooling)) |
| Complete | `IConnectionProvider.Complete(parsed, connection, server)` once after `DetectAsync`, on the same open connection; `redactedConnectionString` is the completed string's `Redacted`, for display only: `/connect` stores nothing, and the Save step stores the completed string it computes itself (Decision Y9); not called when open or detect fails ([13](13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)) |
| Log | One record `gateway.connect` per request with `Dialect`, `Outcome` (`ok`, the code, or `request-cancelled`), `Attempts` (1 or 2), `DurationMs`; nothing else |
| Duration | `durationMs` = `TimeProvider` elapsed from handler start to answer, both attempts included |

```mermaid
sequenceDiagram
  participant C as Console Connect stepper
  participant E as TestConnectionString endpoint
  participant R as IDialectRegistry
  participant P as Pack IConnectionProvider + IErrorMapper
  participant T as Target DB
  C->>E: POST /api/v1/connect {dialect, connectionString}
  E->>R: Resolve(dialect, Connect)
  R-->>E: pack or 400 dialect-not-supported
  E->>P: Parse(raw) → canonical + redacted (or 400)
  loop at most 2 attempts
    E->>T: OpenAsync (10 s budget)
    E->>P: DetectAsync (30 s budget)
    E->>P: Complete(parsed, connection, server)
    alt network / timeout / TLS (incl. OperationCanceledException at Open) on attempt 1
      E->>P: ClearPool(connection), retry
    end
  end
  E-->>C: 200 ConnectResultDto or 422 one code
```

### Categorized connect failures

Every failure is a ProblemDetails with one code below, a safe `detail` (no connection string, password or host secret), `providerErrorNumber` when the driver gives one, and `traceId`. Classification uses the driver's exception type and error number (Assumption: exact numbers per driver are fixed in contract tests).

| Category | Code | HTTP | Example signals | Safe message example |
|---|---|---|---|---|
| Network / DNS | `connect-network-unreachable` | 422 | `SocketException` host not found / refused; SqlClient 53, 11001; Npgsql `SocketException` | "Host could not be reached. Check host name, port and firewall." |
| Timeout | `connect-timeout` | 422 | Open exceeds 10 s; SqlClient -2 | "The server did not answer within 10 s." |
| Authentication | `connect-auth-failed` | 422 | SqlClient 18456; PostgreSQL `28P01`/`28000` | "Login failed for the given user." |
| TLS | `connect-tls-failed` | 422 | `AuthenticationException`; SqlClient handshake errors | "TLS handshake failed. Check the server's TLS 1.2 support and the encryption settings." SQL Server (2012+ and 2008) uses one shared hint, defined in the [SQL Server 2012+ Connect story](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-connect-sql-server.md): check `Encrypt` and `TrustServerCertificate`, the TLS 1.2 builds (2008 SP4 10.0.6547.0, 2008 R2 SP3 10.50.6542.0, 2012/2014 KB3135244), and `Encrypt=false` does not avoid TLS |
| Database not found | `connect-database-not-found` | 422 | SqlClient 4060; PostgreSQL `3D000` | "Database not found or not accessible." |
| Unsupported server | `server-version-unsupported` | 422 | Server below the dialect minimum: PostgreSQL 12, Firebird 3 in release 1; roadmap packs: SQL Anywhere 17, MySQL 8.0.19, MariaDB 10.5, SQL Server major < 10 (2008); Oracle 12c while Oracle is set aside (Decisions N1, O1, Z3) | "<Dialect> <minimum> or later is required." |
| Other driver error | `connect-driver-error` | 422 | Anything else | "The driver reported error <number>." |

```json
{ "type": "https://errors.beehexa.com/rdbms/connect-tls-failed", "title": "TLS handshake failed",
  "status": 422, "code": "connect-tls-failed",
  "detail": "TLS handshake failed. Check the server's TLS 1.2 support and the encryption settings.",
  "providerErrorNumber": 0, "traceId": "00-..." }
```

`POST /api/v1/connections` request adds `name`, `tags`, `policy` (`environment` is roadmap with MCP, Decision Z2, and is not part of the release-1 request or response). Response 201 with `Location` and:

```json
{ "id": "01JF...", "name": "SQL Account demo", "dialect": "firebird",
  "health": "unknown", "conditions": [ { "type": "Reachable", "status": "unknown", "reason": "never-tested", "message": "", "lastTransitionAt": "2026-12-12T09:00:00Z", "lastCheckedAt": null } ], "redactedConnectionString": "DataSource=fb;Database=ACC.FDB;User=SYSDBA;Password=***",
  "policy": { "maxPageSize": 200, "timeoutSeconds": 30, "allowWrites": true, "allowCount": false },
  "tags": ["demo"], "lastConnectedAt": null, "etag": "\"1\"" }
```

Error codes (defined in the [error-code registry](10-minimal-api-catalog.md#error-code-registry)): the connect categories above, `connection-string-invalid` (400), `connection-string-key-not-allowed` (400), `connection-not-found` (404), `connection-name-taken` (409), `credentials-unreadable` (409), `if-match-required` (428), `precondition-failed` (412).

## Test, save and analyze: three independent calls

```mermaid
sequenceDiagram
  participant U as Console (Connect button)
  participant B as BFF
  participant G as Gateway
  participant T as Target DB
  participant M as System store
  U->>B: 1. POST /proxy/rdbms/v1/connect
  B->>G: POST /api/v1/connect
  G->>T: Open (connect timeout 10 s), version query
  G->>T: Complete (display only, nothing stored)
  G-->>U: 200 version + capabilities + redacted completed string, or 422 categorized code
  U->>B: 2. POST /proxy/rdbms/v1/connections
  B->>G: POST /api/v1/connections
  G->>T: Open, version query, Complete (Decision Y9)
  G->>M: Encrypt the completed string, INSERT rdbms_connections + rdbms_conn_keys
  G-->>U: 201 Location, redacted body (no analyze)
  U->>B: 3. POST /proxy/rdbms/v1/analyze (X-Connection-Id)
  B->>G: POST /api/v1/analyze
  G-->>U: 202 runId
  loop until succeeded or failed
    U->>G: GET /api/v1/analyze/runs/{runId}
  end
```

The gateway never chains these calls. Each one succeeds or fails on its own, so a failed analyze leaves the saved connection intact.

## Pooling

ADO.NET pooling keyed by the canonical string. On `PUT` or `DELETE`, call the driver's `ClearPool` for the old string where the driver offers it (Assumption for Oracle/Firebird), and invalidate the [data-plane read cache](00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l) entry before answering.

| Rule (decision L) | Detail |
|---|---|
| Connect vs command timeout | Connect timeout 10 s (forced setting); command timeout = `policy.timeoutSeconds` (≤ 30 s), enforced by the executor's per-statement budget token (`DbCommand.CommandTimeout` is advisory, [13 Notes](13-core-pipeline-and-dialect-packs.md#notes)); health-check job timeout 15 s ([12](12-background-jobs.md#runtime-decision-k-quartznet-4100-ramjobstore)) |
| SQL Server blocking period | `Pool Blocking Period=NeverBlock` is forced, so after one failed open the pool does not fail every open for 5–60 s |
| Connectivity failure | On a connect-category failure (`connect-network-unreachable`, `connect-timeout`, `connect-tls-failed`) the caller calls `ClearPool` for that string and retries **once**; the second failure is reported. Applies to retest, analyze open and the health check |
| Drivers that ignore cancellation | ODP.NET and FirebirdClient may ignore the cancellation token during open (Assumption, verify in the packs' Connect stories); the request or job slot is released by its timeout, and the blocked driver thread is a listed residual risk |

## Notes

- Decision: 2026-12-14 (P1 consolidation). The stale "SQL Server must be 2012 or later" sentence is replaced (Decision N1 accepts 2008). The Firebird, SQL Anywhere, MySQL, MariaDB, PostgreSQL and SQL Server rows now restate the refined dialect pack designs: Firebird version query with `MON$SQL_DIALECT` and dialect-1 rejection, allowlist and capabilities; SQL Anywhere driver modes, allowlist and rejected keys, forced settings, NULL order, quoting and positional parameters; MySQL and MariaDB target versions, 11 forced settings and the MySqlConnector licence choice; SQL Server `maxParameters=2098`, `OUTPUT … INTO @out` and the `UPDLOCK, SERIALIZABLE` upsert without `MERGE`; PostgreSQL `maxParameters=65535` and `identifierQuote`. Each pack's design stays the source of truth for its values.
- Decision: 2026-12-14 (Decision P3, user). PostgreSQL 19 is the first acceptance target and 12 stays the minimum; `identityOverride` per pack.
- Decision: 2026-12-14 (Decision P4, user). Write caps added to the policy (superseded by Decision P5, see below). The MySQL and MariaDB capability flag for a supplied identity `0` is removed: a supplied `0` follows the server's native behaviour (a new key is generated unless `sql_mode` has `NO_AUTO_VALUE_ON_ZERO`) and the generated key is returned as usual.
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). The policy fields `maxInsertRows` and `maxAffectedRows` and the 10,000-row ceiling are removed. Every write is limited to 1,000 rows by the core constant `Limits.MaxWriteRows` ([write limit](#write-limit-and-policy-limits-decision-p5)); configurable caps and a ceiling are deferred. The heading anchor `policy-limits-decision-p4` is kept for existing links.
- Decision: 2026-12-14 (Decision Y1, user). Changing a connection's environment (sandbox ↔ production) needs no confirmation in the API or the console; marking a connection `production` is the authorization. An environment badge may be shown and never blocks.
- Decision: 2026-12-14 (Decision Y8, user). The console policy form is deferred; the policy is changed through `PATCH /api/v1/connections/{id}/policy` only.
- Decision: 2026-12-14 (Decision Y9, user). The Save step stores the completed connection string: `POST /api/v1/connections` and a `PUT` with a new string open the target once, run `DetectAsync` and `Complete`, and store the completed string; `/connect` (the Test step) only displays its redacted form. Retest does not re-store the string; a server setting that `Complete` reads (for example the MySQL `sql_mode`) is picked up when the connection is saved again.
- Decision: 2026-12-14 (Decision Y10, user). A major-10 SQL Server returns `server-version-unsupported` until the SQL Server 2008 pack's Connect story ships; from then on it routes to the 2008 variant.
- Decision: 2026-12-14 (Decision Y11, architect; divergences from the E04, E09, E11 and E15 refinements). Capability enum values are kebab-case everywhere (`fetch-first`, `overriding-system-value`, `identity-insert`); the conditions migration is `R3_Connections` (as in [00](00-system-store-and-bootstrap.md)); the SQL Server 2008 TLS row and driver matrix follow claim RD-SS08-1 and the one shared SQL Server TLS hint; the PostgreSQL parsing row links its pack section.
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). Release 1 accepts PostgreSQL (reference, slice U3) and Firebird (slice U9); the parsing, driver and capability tables list PostgreSQL first and Firebird second, and mark the SAP SQL Anywhere, MySQL, MariaDB and SQL Server rows roadmap (Oracle set aside); the SQL Server 2008 section is marked roadmap; content is kept. The connection `environment` column, the `PATCH …/environment` endpoint, the `environment` list filter and the request and response field are roadmap with MCP (Decision Z2); the `/connect` example now uses PostgreSQL.
- Decision: 2026-12-14 (architect r16; closes the story 19.2 open question). `/connect` and retest keep their own open flow (open, `DetectAsync`, `Complete` for `/connect`, one retry after `ClearPool`, `gateway.connect` log) and do not call `CommandExecutor`, whose open step serves data-plane commands on a stored `ConnectionHandle` without retry or detect. Both use the 13a open classification order, now restated in the connect endpoint contract's "Open classification" row. `PATCH …/policy` answers 404 `connection-not-found` for an unknown id like every other `/connections/{id}` endpoint ([10](10-minimal-api-catalog.md#control-plane-route-group-apiv1) UpdatePolicy row).
