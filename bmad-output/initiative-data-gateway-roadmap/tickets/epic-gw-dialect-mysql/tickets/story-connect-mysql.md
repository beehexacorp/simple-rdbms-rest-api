---
id: 6
type: story
title: "Connect to MySQL"
parent: "epic-gw-dialect-mysql"
covers: ["REQ-01", "REQ-05", "REQ-06", "REQ-07", "REQ-08", "REQ-09"]
okrs: []
invariants: ["INV-7", "INV-19", "INV-20", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mysql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-mysql.md"]
after: ["10.6"]
refined: true
hitl: false
risk: low
---

# Connect to MySQL

## Description

A developer picks MySQL in the console, tests and saves a MySQL 8.0.19+ connection, and sees its version and capabilities; a MariaDB server or an older MySQL is refused with a clear code.

## Requirements

- **REQ-01 — Connect contract:** WHEN R3 calls the neutral connect endpoint with `dialect=mysql`, the MySQL pack shall parse the string and detect the server through `IConnectionProvider`.
- **REQ-01 — Version query:** WHEN connected, the MySQL pack shall read `SELECT VERSION(), @@SESSION.sql_mode` on the open connection.
- **REQ-01 — Accepted versions:** WHEN the version is 8.0.19 or later (majors 8, 9 and calendar 26+), the MySQL pack shall return `ServerInfo` with the designed MySQL capabilities.
- **REQ-01 — Forced settings:** The MySQL pack shall overwrite the 12 forced settings of the design, whatever the user wrote.
- **REQ-01 — Found rows:** The MySQL pack shall force `UseAffectedRows=false`, so an update reports matched rows to the R6 OData key writes.
- **REQ-01 — Redaction:** The MySQL pack shall redact `Password` and `pwd` as `***` in the redacted string.
- **REQ-01 — Pool reset:** WHEN R3 retries a connect-category failure, the MySQL pack shall clear the pool through `MySqlConnection.ClearPool`.
- **REQ-01 — Console picker:** The console Connect sheet shall enable MySQL with its example connection string and field hints.
- **REQ-07 — Unparsable string:** IF the generic builder cannot split the string, THEN the MySQL pack shall throw `connection-string-invalid`.
- **REQ-07 — Key not allowed:** IF a key is outside the MySQL allowlist, THEN the MySQL pack shall throw `connection-string-key-not-allowed` naming the keys only.
- **REQ-05 — Wrong family:** IF the version carries a `MariaDB` marker, THEN the MySQL pack shall throw `server-dialect-mismatch`.
- **REQ-06 — Old server:** IF the leading `major.minor.patch` is unparsable or below 8.0.19, THEN the MySQL pack shall throw `server-version-unsupported`.
- **REQ-08 — Backslash mode on:** WHEN the detected `sql_mode` contains `NO_BACKSLASH_ESCAPES`, the MySQL pack `Complete` shall return the canonical string with `No Backslash Escapes=true`.
- **REQ-08 — Backslash mode off:** WHEN the detected `sql_mode` lacks `NO_BACKSLASH_ESCAPES`, the MySQL pack `Complete` shall return the canonical string with `No Backslash Escapes=false`.
- **REQ-09 — Connect errors:** IF a connect raises a `MySqlException`, THEN the MySQL pack `Map` shall return the connect code of the [error map](../../../../arch-data-gateway/detail-design/dialects/mysql.md#error-map).
- **REQ-09 — Other numbers:** IF the error number is outside the connect map, THEN the MySQL pack shall return `connect-driver-error` with the number and a sanitized message.

## Invariants & Boundaries

- Binding invariants: INV-7 (10 s connect cap through `ConnectionTimeout=10`), INV-19 (no secret exposure), INV-20 (one error registry), INV-26 (spec-first tests), INV-27 (real-database tests)
- Must not change: the neutral connect endpoint of [R3 story 1](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md) and the pack contract of [core story 1](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md); implement them, do not fork them.
- Out of scope: Analyze, Read SQL and Write SQL of this pack; audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

Each case runs the MySQL provider or error mapper on the scripted doubles of [core story 7](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md); no database is involved.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| CM-1 | Happy | `Server=db;Database=sales;User ID=gw;Password=s3cret` | `Parse` | `Canonical` holds the 12 forced settings (`No Backslash Escapes=False` and `Use Affected Rows=False` among them); `Redacted` shows `Password=***`; `ToString()` returns `Redacted` |
| CM-2 | Exceptional | `Server=db;Database=sales;User ID=gw;Logging=true;Pipe Name=x`; then `Server=db;Database` (no `=`) | `Parse` each | `connection-string-key-not-allowed` naming `Logging, Pipe Name` (no value); `connection-string-invalid` |
| CM-3 | Edge | `…;AllowLoadLocalInfile=true;GuidFormat=Char36;Connection Timeout=60` | `Parse` | All three forced back (`False`, `None`, `10`); no error |
| CM-4 | Happy | Detect row `("9.7.2", "ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION")` | `DetectAsync` | `ServerInfo("9.7.2", 9.7.2, caps)` with the design capabilities, `UpsertMatchesAnyUniqueKey=true`, `ServerNotice=null` |
| CM-5 | Edge | Versions `8.0.19`, `8.4.3-standard`, `26.10.0` | `DetectAsync` each | Accepted with versions 8.0.19, 8.4.3, 26.10.0 |
| CM-6 | Exceptional | Versions `11.8.2-MariaDB-ubu2404`, `8.0.18`, `5.7.44-log`, `garbage` | `DetectAsync` each | `server-dialect-mismatch`; then `server-version-unsupported` for the other three |
| CM-7 | Edge | `sql_mode` with `NO_BACKSLASH_ESCAPES` and default options; then the default mode with `No Backslash Escapes=true` written by the user; then `ANSI_QUOTES` only | `DetectAsync`, then `Complete` on the same connection, each | `Canonical` has `No Backslash Escapes=True`; `False`; `False`; `ServerNotice` null in all three; `Redacted` changes the same way |
| CM-8 | Exceptional | `MySqlException` numbers 1045, 1044, 1049; 1042 `Connect Timeout expired.`; 1042 with inner `AuthenticationException`; 1042 `Server does not support SSL`; 1042 with inner `SocketException`; 1251 | `Map` each | `connect-auth-failed`, `connect-database-not-found` ×2, `connect-timeout`, `connect-tls-failed` ×2, `connect-network-unreachable`, `connect-driver-error` with number 1251 |
| CM-9 | Contract (INV-19) | Every case above with `Password=s3cret` and a driver message containing `s3cret` | Inspect results, exceptions and logs | No `s3cret` anywhere |
| CM-10 | Contract | The capabilities golden | `CapabilitiesFor(9.7.2)` serialized camelCase | Byte-equal to the golden (`identityOverride "none"`, `maxLikePatternBytes null`) |
| CM-11 | Contract | A `MySqlConnection` double | `ClearPool` | `MySqlConnection.ClearPool` is called once for that connection |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 | Mocked version `8.4.3` and `9.7.2` (CM-4, CM-5, CM-10) | 200; `dialect=mysql`; capabilities as designed | Unit + API test (mocked driver) |
| REQ-01 | Forced settings, found rows, redaction, pool (CM-1, CM-3, CM-11) | 12 forced settings incl. `Use Affected Rows=False`; `Password=***`; pool cleared | Unit |
| REQ-01 | Console: pick MySQL and Connect (mocked driver) | ✅ Connected with version 8.4.3 | Playwright |
| REQ-05 | Mocked `11.8.2-MariaDB` with `dialect=mysql` (CM-6) | 422 `server-dialect-mismatch` | Unit |
| REQ-06 | Mocked `8.0.18`, `5.7.44`, `garbage` (CM-6) | 422 `server-version-unsupported` | Unit |
| REQ-07 | CM-2 | 400 `connection-string-key-not-allowed` (key names only); 400 `connection-string-invalid` | Unit |
| REQ-08 | CM-7 | `No Backslash Escapes` follows the detected mode | Unit |
| REQ-09 | CM-8 | Connect codes as mapped; 1251 → `connect-driver-error` | Unit (error mapper) |
| INV-7 | CM-3 | `Connection Timeout=60` forced back to `10` | Unit |
| INV-19 | CM-9 | No password or decrypted string in any output | Log + response assertion |
| INV-20 | CM-8 | Every code exists in the error-code registry | Unit (registry lookup) |
| INV-26 | Default test command | Every case above passes with no database; the real-DB case is skipped by its trait | CI default run |
| INV-27 | Designated real-DB test RDB-MY-1 (opt-in `[Trait("Category","RealDb")]`, runs only on a DevOps environment the user designates): good string and wrong database on MySQL 9.7 LTS or 8.4 LTS; RDB-MY-6 on a server whose `sql_mode` DevOps set to `NO_BACKSLASH_ESCAPES` (the test never changes `sql_mode`) | Connected with capabilities; wrong database → `connect-database-not-found`; `a\b` round-trips unchanged. RDB-MY-1 creates nothing; RDB-MY-6 drops its `gw_rdb_<runId>_escapes` table and reports Q-MY-TAB `SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME LIKE 'gw\|_rdb\|_<runId>\|_%' ESCAPE '\|'` returning 0 | Real-DB test (opt-in) |

Verify: POST /api/v1/connect with `dialect=mysql` against a mocked driver returning `8.4.3` returns MySQL capabilities, and a MariaDB version string returns `server-dialect-mismatch`.

## References

- parent — [epic-gw-dialect-mysql](../epic-gw-dialect-mysql.md), section Requirements
- design — [MySQL dialect design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#connect--parse-forced-settings-and-detection), sections Connect, Error map and [Connect contract](../../../../arch-data-gateway/detail-design/dialects/mysql.md#connect-contract)
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#parsing-and-redaction-per-driver), section Parsing and redaction per driver
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections), section Connections
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — [MySQL dialect digest](../../../../research-data-gateway/digests/dialect-mysql.md) (MY-27 … MY-31)
- sibling — [Connect to MariaDB](../../epic-gw-dialect-mariadb/tickets/story-connect-mariadb.md), which derives from this provider
- claims — [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#cleanup-evidence-queries), RDB-MY-1, RDB-MY-6, Q-MY-TAB

## Notes

- Waits on `3.1` (pack contract and registry), `3.7` (scripted ADO.NET doubles), `4.1` (neutral connect endpoint and Connect sheet) and `11.6` (PostgreSQL Connect, Decision O1 order) because: these entry pins are the real prerequisites of the cases above.
- Decision: 2026-12-14 (Decision P1). Moved from story 2 of the former epic R3.1 to story 6 of this pack, first in build order.
- Decision: 2026-12-14 (Decision O1). The MariaDB pack reuses this story's parse, forced settings, `sql_mode` handling and connect error map unchanged: its [Connect story](../../epic-gw-dialect-mariadb/tickets/story-connect-mariadb.md) derives from this provider and mapper.
- Decision: 2026-12-14 (source: [MySQL design](../../../../arch-data-gateway/detail-design/dialects/mysql.md), Versions row). MySQL 9.7 LTS is targeted first, then 8.4 LTS and the 26.x Innovation releases.
- Decision: 2026-12-14 (source: [MySQL design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#connect--parse-forced-settings-and-detection), Capabilities table). `MaxParameters = 65535` (`ER_PS_MANY_PARAM`); MySqlConnector interpolates on the client, so `max_allowed_packet` is the real bound.
- Decision: 2026-12-14 (source: [MySQL design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#connect--parse-forced-settings-and-detection), Forced settings). `ApplicationName` stays a forced key although MySqlConnector deprecates it in favour of `MySqlDataSourceBuilder.UseName`.
- Decision: 2026-12-14 (Decision M4). The pack sets `No Backslash Escapes` through the core `Complete` seam, which R3 story 1 calls after `DetectAsync`; no `server-sql-mode-unsupported` code exists.
- Decision: 2026-12-14 (Decisions P3, P4). `IdentityOverride = None`; `IdentityZeroGenerates` is removed, and the Write SQL story returns the generated key for a supplied `0`.
- Decision: 2026-12-14 (R6 handoff). [OData key writes](../../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-odata-key-writes.md) rely on `UseAffectedRows=false` so an unchanged PATCH is not `key-not-found`; CM-1 proves the forced value.
- Decision: 2026-12-14 (UX basis). The picker follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with states from 08, Connections.
- Risk: low — a connect defect shows at once in the test step and blocks no stored data.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
