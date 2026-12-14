---
id: 6
type: story
title: "Connect to MariaDB"
parent: "epic-gw-dialect-mariadb"
covers: ["REQ-01", "REQ-05", "REQ-06", "REQ-07", "REQ-08", "REQ-09"]
okrs: []
invariants: ["INV-7", "INV-19", "INV-20", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mariadb.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mysql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-mariadb.md"]
after: ["12.6"]
refined: true
hitl: false
risk: medium
---

# Connect to MariaDB

## Description

A developer picks MariaDB in the console, tests and saves a MariaDB 10.5+ connection, and sees its version and the MariaDB capabilities; a MySQL server or an older MariaDB is refused with a clear code.

## Requirements

- **REQ-01 — Connect contract:** WHEN R3 calls the neutral connect endpoint with `dialect=mariadb`, the MariaDB pack shall parse the string and detect the server through `IConnectionProvider`.
- **REQ-01 — Reused parse:** The MariaDB pack shall reuse the MySQL `Parse` unchanged, with the MySQL allowlist, redaction and 12 forced settings.
- **REQ-01 — Found rows:** The MariaDB pack shall keep the inherited `UseAffectedRows=false`, so an update reports matched rows to the R6 OData key writes.
- **REQ-01 — Version query:** WHEN connected, the MariaDB pack shall read `SELECT VERSION(), @@SESSION.sql_mode` on the open connection.
- **REQ-01 — Version prefix:** WHEN the version starts with the legacy `5.5.5-` prefix, the MariaDB pack shall parse the version after the prefix.
- **REQ-01 — Capabilities 10.5–12.x:** WHEN the version is 10.5 to 12.x, the MariaDB pack shall return `ReturningOn=["insert","delete"]` and `ServerGeneration="10.5+"`.
- **REQ-01 — Capabilities 13.0+:** WHEN the version is 13.0 or later, the MariaDB pack shall add `"update"` to `ReturningOn` and return `ServerGeneration="13.0+"`.
- **REQ-01 — Shared capabilities:** The MariaDB pack shall return the other capability fields as the MariaDB design states, with `SupportsReturning=true` and `SupportsSequences=true`.
- **REQ-01 — Pool reset:** WHEN R3 retries a connect-category failure, the MariaDB pack shall clear the pool through the inherited `ClearPool`.
- **REQ-01 — Console picker:** The console Connect sheet shall enable MariaDB with its example connection string and field hints.
- **REQ-07 — Key not allowed:** IF a key is outside the MySQL allowlist, THEN the MariaDB pack shall throw `connection-string-key-not-allowed` naming the keys only.
- **REQ-05 — Wrong family:** IF the version carries no `MariaDB` marker, THEN the MariaDB pack shall throw `server-dialect-mismatch`.
- **REQ-06 — Old server:** IF the version is unparsable or below 10.5, THEN the MariaDB pack shall throw `server-version-unsupported`.
- **REQ-08 — Backslash mode:** WHEN the detected `sql_mode` contains `NO_BACKSLASH_ESCAPES`, the inherited `Complete` shall return the canonical string with `No Backslash Escapes=true`.
- **REQ-09 — Connect errors:** IF a connect raises a `MySqlException`, THEN the MariaDB pack shall return the code of the unchanged MySQL connect map.

## Invariants & Boundaries

- Binding invariants: INV-7 (10 s connect cap through the inherited `ConnectionTimeout=10`), INV-19 (no secret exposure), INV-20 (one error registry), INV-26 (spec-first tests), INV-27 (real-database tests)
- Must not change: the neutral connect endpoint of [R3 story 1](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md), the pack contract of the core pipeline and the MySQL connect classes (derive, do not edit their behaviour).
- Out of scope: Analyze, Read SQL and Write SQL of this pack; audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

Each case runs the MariaDB provider on the scripted doubles of [core story 7](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md); no database. Parse and the connect error map are covered once by CM-1 … CM-3 and CM-8 of [Connect to MySQL](../../epic-gw-dialect-mysql/tickets/story-connect-mysql.md) and run here through one parametrized test over both providers.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| CA-1 | Happy | Version `12.3.2-MariaDB-ubu2404`, default `sql_mode` | `DetectAsync` | `ServerInfo` version 12.3.2; `ReturningOn=["insert","delete"]`, `ReturningRows=Multiple`, `SupportsSequences=true`, `UpsertMatchesAnyUniqueKey=true`, `IdentityOverride=None`, `MaxLikePatternBytes=null`, `ServerGeneration="10.5+"` |
| CA-2 | Edge | Versions `10.5.0-MariaDB`, `5.5.5-10.11.9-MariaDB-log`, `13.0.2-MariaDB` | `DetectAsync` each | Accepted as 10.5.0, 10.11.9, 13.0.2; the 13.0.2 record adds `"update"` to `ReturningOn` and `ServerGeneration="13.0+"` |
| CA-3 | Exceptional | Versions `8.4.3`, `9.7.2-commercial`, `10.4.34-MariaDB`, `MariaDB` | `DetectAsync` each | `server-dialect-mismatch` ×2; `server-version-unsupported` ×2 |
| CA-4 | Contract | The capabilities golden (12.3.2 and 13.0.2 records) | `CapabilitiesFor` serialized camelCase | Byte-equal; differs from the MySQL golden only in the REQ-01 difference fields |
| CA-5 | Contract (reuse) | `Server=db;Database=sales;User ID=gw;Password=s3cret;Logging=true`; then `…;AllowLoadLocalInfile=true;UseAffectedRows=true` | `Parse` on both providers | `connection-string-key-not-allowed` naming `Logging`; then `Allow Load Local Infile=False` and `Use Affected Rows=False` forced; same result as the MySQL provider |
| CA-6 | Contract (INV-19) | CA-1 … CA-5 with `Password=s3cret` | Inspect results, exceptions and logs | No `s3cret` anywhere |
| CA-7 | Contract (reuse) | Version `12.3.2-MariaDB` with a `sql_mode` containing `NO_BACKSLASH_ESCAPES`; then the default mode | `DetectAsync`, then `Complete` on the same connection | `Canonical` has `No Backslash Escapes=True`; then `False` (one parametrized test with MySQL CM-7 over both providers) |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 | Mocked `12.3.2-MariaDB-ubu2404` (CA-1, CA-4) | 200; `dialect=mariadb`; capabilities as designed; `serverVersion=12.3.2` | Unit + API test (mocked driver) |
| REQ-01 | Mocked `13.0.2-MariaDB` and `5.5.5-10.11.9-MariaDB-log` (CA-2) | `returningOn` includes `update` on 13.0.2; the prefixed version parses as 10.11.9 | Unit |
| REQ-01 | Forced settings and found rows (CA-5) | `Use Affected Rows=False` and the other forced settings as on MySQL | Unit (parametrized over both providers) |
| REQ-01 | Console: pick MariaDB, paste the example, Connect (mocked driver) | Stepper ✅ Test ✅ Save; row shows the version 12.3.2 | Playwright |
| REQ-05 | Mocked `8.4.3` and `9.7.2-commercial` with `dialect=mariadb` (CA-3) | 422 `server-dialect-mismatch` | Unit |
| REQ-06 | Mocked `10.4.34-MariaDB` and `MariaDB` (CA-3) | 422 `server-version-unsupported` | Unit |
| REQ-07 | CA-5 | 400 `connection-string-key-not-allowed` naming `Logging` | Unit |
| REQ-08 | CA-7 | `No Backslash Escapes` follows the detected mode | Unit |
| REQ-09 | Mocked `MySqlException` 1045 / 1049 / 1042 variants (MySQL CM-8 over both providers) | Codes as in the MySQL connect map | Unit (shared parametrized mapper test) |
| INV-7 | MySQL CM-3 over both providers | `Connection Timeout=60` forced back to `10` | Unit |
| INV-19 | CA-6 | No password or decrypted string in any output | Log + response assertion |
| INV-20 | REQ-05, REQ-06, REQ-09 rows | Every code exists in the error-code registry | Unit (registry lookup) |
| INV-26 | Default test command | Every case above passes with no database; the real-DB case is skipped by its trait | CI default run |
| INV-27 | Designated real-DB test RDB-MA-1 (opt-in `[Trait("Category","RealDb")]`, runs only on a DevOps environment the user designates): good string and wrong password on MariaDB 12.3 LTS | Connected with the real version; wrong password → `connect-auth-failed`; the case creates nothing, and Q-MY-TAB `SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME LIKE 'gw\|_rdb\|_<runId>\|_%' ESCAPE '\|'` returning 0 is reported with "no object created" | Real-DB test (opt-in) |

Verify: POST /api/v1/connect with `dialect=mariadb` against a mocked driver returning `12.3.2-MariaDB-ubu2404` returns MariaDB capabilities, and a MySQL version string returns `server-dialect-mismatch`.

## References

- parent — [epic-gw-dialect-mariadb](../epic-gw-dialect-mariadb.md), section Requirements
- design — [MariaDB dialect design](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#differences-from-mysql-moved-from-02), sections Differences from MySQL, Pack members and [Connect contract](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#connect-contract)
- design — [MySQL dialect design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#connect--parse-forced-settings-and-detection), section Connect (inherited parse and forced settings)
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#capabilities-detection), section Capabilities detection
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections), section Connections
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — [MariaDB dialect digest](../../../../research-data-gateway/digests/dialect-mariadb.md) (MA-3, MA-16, MA-18)
- sibling — [Connect to MySQL](../../epic-gw-dialect-mysql/tickets/story-connect-mysql.md) (base provider and mapper)
- claims — [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#cleanup-evidence-queries), RDB-MA-1, Q-MY-TAB

## Notes

- Waits on `3.1` (pack contract and registry), `3.7` (scripted ADO.NET doubles), `4.1` (neutral connect endpoint and Connect sheet) and `12.6` (Connect to MySQL, whose provider and mapper this story derives from) because: these entry pins are the real prerequisites of the cases above.
- Decision: 2026-12-14 (MySQL reuse). This story derives from the MySQL provider and mapper and reuses their parse, allowlist, forced settings, `sql_mode` handling, `ClearPool` and connect map unchanged; only the identity check, version floor and capabilities are MariaDB's own.
- Decision: 2026-12-14 (R6 handoff, source: [MariaDB design](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#pack-members), Pack members). [OData key writes](../../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-odata-key-writes.md) rely on the inherited `UseAffectedRows=false` so an unchanged PATCH is not `key-not-found`; CA-5 proves it.
- Decision: 2026-12-14 (source: [MariaDB design](../../../../arch-data-gateway/detail-design/dialects/mariadb.md), Versions row). MariaDB 12.3 LTS (12.3.2 in the cases) is targeted first, then 11.8, 11.4, 10.11 LTS and the rolling 13.x.
- Decision: 2026-12-14 (source: [01 Drivers](../../../../arch-data-gateway/detail-design/01-connections.md#drivers-decision-2026-12-12-latest-supported-on-net-10) and the MariaDB design Versions row). 10.5 stays the floor although it left community support on 2025-06-24, because the requirement is `INSERT … RETURNING` and no user decision raised it.
- Decision: 2026-12-14 (Decision P1). Moved from story 1 of the former epic R3.1 to story 6 of this pack.
- Decision: 2026-12-14 (Decisions P3, P4, M4). `IdentityOverride = None`; `IdentityZeroGenerates` is removed; `No Backslash Escapes` comes from the inherited `Complete`.
- Decision: 2026-12-14 (UX basis). The picker follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with states from 08, Connections.
- Assumption: the `5.5.5-` prefix appears only in the handshake of old servers, not in `SELECT VERSION()`; skipping it is defensive and costs one regex group.
- Risk: medium — mixing up the two MySQL-family servers would send MySQL SQL to MariaDB or the reverse, caught at the connect test.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
