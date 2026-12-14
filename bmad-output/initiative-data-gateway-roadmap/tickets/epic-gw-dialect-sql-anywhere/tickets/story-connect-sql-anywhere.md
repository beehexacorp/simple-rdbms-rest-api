---
id: 6
type: story
title: "Connect to SAP SQL Anywhere"
parent: "epic-gw-dialect-sql-anywhere"
covers: ["REQ-01"]
okrs: []
invariants: ["INV-7", "INV-19", "INV-20", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-anywhere.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: []
refined: true
hitl: false
risk: high
---

# Connect to SAP SQL Anywhere

## Description

A developer tests an SAP SQL Anywhere 17 connection string from the console and gets its version and capabilities, through the SAP provider on Windows or ODBC on Linux. A host without the SAP client gets a clear `driver-not-installed` answer while every other dialect keeps working.

## Requirements

Values, key lists and code tables live in the [dialect design, Connect](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#connect) and [Error map](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#error-map); the members are in [Pack contracts, Connect part](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#connect-part-story-6).

- **REQ-01 — Provider mode:** WHEN `RDBMS_SQLANYWHERE_CLIENT_DIR` names a directory, the dialect pack shall load the SAP .NET Core provider from that directory.
- **REQ-01 — ODBC mode:** WHEN `RDBMS_SQLANYWHERE_CLIENT_DIR` is `odbc`, the dialect pack shall use the `System.Data.Odbc` factory with the `SQL Anywhere 17` driver.
- **REQ-01 — Missing client:** IF the setting is unset or the driver fails to load, THEN the connection provider shall throw `driver-not-installed` naming the dialect and the setting.
- **REQ-01 — Other dialects:** WHILE the SAP client is missing, the gateway shall keep connecting every other dialect.
- **REQ-01 — Parse:** WHEN the neutral connect endpoint receives a `sqlanywhere` string, the connection provider shall parse it with the driver mode's connection-string builder.
- **REQ-01 — Short names:** The connection provider shall fold `UID`, `PWD`, `DBN` and `ENG` to `UserID`, `Password`, `DatabaseName` and `ServerName`.
- **REQ-01 — Invalid string:** IF the string is unparsable or lacks `Host`/`ServerName`, `DatabaseName` or `UserID`, THEN the connection provider shall return 400 `connection-string-invalid`.
- **REQ-01 — Allowlist:** IF the string holds a key outside the design allowlist, THEN the connection provider shall return 400 `connection-string-key-not-allowed` naming only the key.
- **REQ-01 — Forced settings:** The connection provider shall apply the forced settings of the dialect design for the active driver mode.
- **REQ-01 — Canonical string:** The connection provider shall use the builder output, keys in ordinal order, as the canonical string and pool key.
- **REQ-01 — Redaction:** The connection provider shall show `Password` as `***` in every redacted string.
- **REQ-01 — Version:** WHEN connected, the connection provider shall read `PROPERTY('ProductVersion')` into `ServerInfo`.
- **REQ-01 — Old version:** IF the major version is below 17, THEN the connection provider shall throw `server-version-unsupported`.
- **REQ-01 — Capabilities:** WHEN the major version is 17, the connection provider shall return the capabilities of the dialect design Connect table.
- **REQ-01 — Connect errors:** IF a connect fails with a SQLCODE, THEN the error mapper shall return the connect code of the dialect design error map.
- **REQ-01 — Error payload:** The error mapper shall return the SQLCODE as `providerErrorNumber` without the driver message.
- **REQ-01 — Other exception types:** IF a provider exception does not derive from `DbException`, THEN the error mapper shall map it through `MapOther` with the same table.
- **REQ-01 — No SQLCODE:** IF an exception carries no SQLCODE, THEN the error mapper shall return null, so the core answers `connect-driver-error`.
- **REQ-01 — Pool:** WHEN R3 clears the pool after a connect-category failure, the connection provider shall release the pool of the active driver mode.
- **REQ-01 — Console:** WHEN the pack is registered, the console's Connect sheet shall offer SAP SQL Anywhere with the design's example string and field hints.

## Invariants & Boundaries

- Binding invariants: INV-7 (time and size bounds: 10 s connect), INV-19 (no secret exposure), INV-20 (one error registry), INV-26 (spec-first tests), INV-27 (real-database tests)
- Must not change: the neutral connect endpoint of [R3 story 1](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md) and the core pack contract of [core story 1](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md) (implement them, do not fork them).
- Out of scope: Analyze (story 1), read SQL (story 7), write SQL and execution errors (story 8); installing the SAP client on any host (DevOps); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 Provider mode, Version, Capabilities | Mocked provider factory returning `17.0.11.7058` for `PROPERTY('ProductVersion')` | 200; `dialect=sqlanywhere`; `serverVersion=17.0.11.7058`; capabilities equal to the dialect design Connect table | Unit + API test (mocked factory) |
| REQ-01 ODBC mode | `RDBMS_SQLANYWHERE_CLIENT_DIR=odbc`, mocked `OdbcConnection` returning the same version | Same capabilities; canonical string contains `Driver=SQL Anywhere 17` | Unit |
| REQ-01 Missing client, Other dialects | Setting unset; loader throws `DllNotFoundException`; loader throws `BadImageFormatException` | 422 `driver-not-installed` naming `RDBMS_SQLANYWHERE_CLIENT_DIR`; a Firebird connect on the same host returns 200 | Unit + API test |
| REQ-01 Old version | Mocked `16.0.0.2798` | 422 `server-version-unsupported` | Unit |
| REQ-01 Parse, Short names, Forced settings, Canonical string, Redaction; INV-7 | `Host=h;DBN=sales;UID=app;PWD=x` in provider mode | Canonical string has `DatabaseName`, `UserID`, `Password`, `AppInfo`, `ConnectionName`, `Connection Timeout=10`, keys in ordinal order; redacted form shows `Password=***` | Unit (builder) |
| REQ-01 Allowlist | Strings with `InitString=…`, `StartLine=…`, `DatabaseFile=…`, `FileDataSourceName=…` | 400 `connection-string-key-not-allowed` naming the key, never its value | Unit (builder) |
| REQ-01 Invalid string | Missing `UserID`; missing both `Host` and `ServerName`; `Host=h;;=;` | 400 `connection-string-invalid` | Unit (builder) |
| REQ-01 Connect errors, Error payload, Other exception types, No SQLCODE; INV-20 | SQLCODE -103, -100, -85, -832, -829, -83, -84, -102 in `OdbcException` and `SAException` shapes; the `SAException` double once from `DbException` (`Map`) and once from `Exception` only (`MapOther`); a plain `InvalidOperationException` | `connect-auth-failed`; `connect-network-unreachable` ×3; `connect-tls-failed`; `connect-database-not-found` ×2; `connect-driver-error`; registry codes only; `providerErrorNumber` = SQLCODE; no message; `MapOther` null for the plain exception | Unit (error mapper) |
| REQ-01 Pool | `ClearPool(c)` in provider mode with a fake loaded `SAConnection` type; then in ODBC mode | Provider: the fake type's `ClearPool` records one call for `c`; ODBC: `OdbcConnection.ReleaseObjectPool()` runs without an exception | Unit |
| REQ-01 Console | Pick SAP SQL Anywhere in the Connect sheet; run step 1 Test with the mocked factory | Example string and field hints shown; step 1 shows ✅ Done with version 17.0.11 | Playwright |
| INV-19 | Logs and responses of every case above | No password and no decrypted connection string | Log + response assertion |
| INV-26 | The default test command | Every case above runs with no database; the real-DB case is skipped | CI run |
| INV-27 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, only on a DevOps environment the user designates): good string and wrong password on SAP SQL Anywhere 17, once per available driver mode | Connected; wrong password → `connect-auth-failed` (-103); the test creates no object and confirms with a `SYS.SYSTAB` query that no `gw_test_%` object exists; the result is reported | Real-DB test (opt-in) |

Verify: `POST /api/v1/connect` with `dialect=sqlanywhere` and a mocked provider factory returning 17.0.11 returns the SQL Anywhere capabilities; ODBC mode returns the same; with no SAP client it returns `driver-not-installed` while Firebird still connects; `InitString` is rejected.

## References

- parent — [epic-gw-dialect-sql-anywhere](../epic-gw-dialect-sql-anywhere.md), section Requirements
- design — [dialects/sql-anywhere.md](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#connect), sections Connect, Error map, Pack contracts (Connect part)
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), section Dialect pack
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections), sections Connections and [Connect flow](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connect-flow-client-side-orchestration)
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md), [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error code registry
- research — [SAP SQL Anywhere dialect digest](../../../../research-data-gateway/digests/dialect-sql-anywhere.md#sources-read), section Sources read (S3, S6, S8)
- story — [R3 story 1](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md), [core story 1](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md), [core story 7](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md), [Connect to Firebird](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/story-connect-firebird.md)
- claims — [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#sap-sql-anywhere), section 2 (SA-RDB-1, SA-RDB-2)

## Notes

- Decision: 2026-12-14 (source: dialects/sql-anywhere.md, Decisions and open items; spine Stack table). Linux hosts use ODBC mode, because SAP documents the .NET Core provider for Windows only (SA-D1).
- Decision: 2026-12-14 (source: research digest, Sources read S6 and S8). The NuGet package is deprecated and targets .NET Framework only; the Core v2.1 provider ships with the SAP client install, and the Developer Edition licence forbids redistribution. The engine-access digest of `research-sql-safety` is historical context only.
- Decision: 2026-12-14 (source: dialects/sql-anywhere.md, Error map). The connect-phase codes ship here because the connect test needs them; the execution codes ship with story 8.
- Decision: 2026-12-14 (P1 consolidation, source: core story 1). `ClearPool` is a core member with a no-op default that this pack overrides; `MapOther` takes a provider exception that does not derive from `DbException`; `MaxLikePatternBytes = 126` replaces a pack-local LIKE limit.
- Decision: 2026-12-14 (Decision P3, source: dialect design Sources read S5). `IdentityOverride = None`: SAP SQL Anywhere writes a supplied `AUTOINCREMENT` value as given.
- Decision: 2026-12-14 (source: initiative Notes, UX basis). The Connect sheet entry follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from 08 Connections and Connect flow; no new UX work.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on mocked-driver tests; the real-DB case runs only on a DevOps environment the user designates, and never blocks the story.
- Decision: 2026-12-14 (Decision P1). Moved from story 4 of the former epic `epic-gw-r3-1-connect-dialects` to story 6 of this pack, first in build order.
- Assumption: `MaxParameters = 2100`, the core default; the manuals give no host-variable limit for one statement (real-DB claim SA-RDB-1).
- Assumption: ODBC mode has no documented login-timeout keyword, so the R3 10 s budget token is the only connect bound there.
- Waits on 3.1 (core contracts and registry) because: the pack implements the core connection-provider and error-mapper contracts and registers in the dialect registry.
- Waits on 3.7 (core executor) because: the checks use the scripted ADO.NET doubles that story delivers.
- Waits on 4.1 (R3 test a connection string) because: the pack plugs into the neutral connect endpoint and the Connect sheet.
- Waits on 9.6 (Connect to Firebird) because: Decision O1 builds each Firebird reference part before the same SAP SQL Anywhere part.
- Risk: high — a wrong allowlist or redaction would run server-side SQL on connect or leak a password.
- Extra check: a reviewer compares the allowlist and rejected keys with the `SAConnectionStringBuilder` key list of the .NET API Reference (S2).
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
