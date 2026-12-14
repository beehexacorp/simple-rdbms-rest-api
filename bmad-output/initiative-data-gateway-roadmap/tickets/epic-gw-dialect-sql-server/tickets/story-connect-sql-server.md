---
id: 6
type: story
title: "Connect to SQL Server 2012 and later"
parent: "epic-gw-dialect-sql-server"
covers: ["REQ-01"]
okrs: []
invariants: ["INV-7", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server.md"]
after: ["13.6"]
refined: true
hitl: false
risk: medium
---

# Connect to SQL Server 2012 and later

## Description

A developer tests and saves a SQL Server 2012 or later connection from the console and sees its version and capabilities, latest server (2025) first. A failed connect returns one categorized reason and never exposes a secret.

## Requirements

- **REQ-01 — Parse:** WHEN a developer tests a `sqlserver` connection string, the SQL Server pack shall parse it with `SqlConnectionStringBuilder`.
- **REQ-01 — Invalid string:** IF the string cannot be parsed or lacks `Data Source` or `Initial Catalog`, THEN the SQL Server pack shall return `connection-string-invalid` (400).
- **REQ-01 — Allowlist:** IF the string holds a key outside the SQL Server allowlist, THEN the SQL Server pack shall return `connection-string-key-not-allowed` (400) naming only the keys.
- **REQ-01 — Integrated security:** IF the string sets `Integrated Security` on a Linux host, THEN the SQL Server pack shall return `connection-string-key-not-allowed` (400).
- **REQ-01 — Forced settings:** The SQL Server pack shall force `Connect Timeout=10`, `Pool Blocking Period=NeverBlock` and `Application Name=beehexa.rdbms.gateway` in the canonical string.
- **REQ-01 — TLS settings kept:** The SQL Server pack shall keep the user's `Encrypt` and `TrustServerCertificate` values in the canonical string.
- **REQ-01 — Redaction:** The SQL Server pack shall replace the `Password` value with `***` in the redacted string.
- **REQ-01 — Pool clear:** WHEN the connect endpoint clears the pool after a connect-category failure, the SQL Server pack shall clear the SqlClient pool of that connection string.
- **REQ-01 — Version query:** WHEN a connection opens, the SQL Server pack shall read the version with `SELECT SERVERPROPERTY('ProductVersion')`.
- **REQ-01 — Capabilities:** WHEN the major version is 11 or later, the SQL Server pack shall return exactly the 2012+ capabilities of the dialect design.
- **REQ-01 — Unsupported version:** IF the major version is below 10, THEN the SQL Server pack shall return `server-version-unsupported` (422).
- **REQ-01 — Major 10 before the 2008 pack (Decision Y10):** IF the major version is 10 before the 2008 Connect story ships, THEN the SQL Server pack shall return `server-version-unsupported` (422).
- **REQ-01 — Major 10 message:** The SQL Server pack shall give that refusal the message "SQL Server 2012 or later is required".
- **REQ-01 — No syntax for major 10:** WHILE the SQL Server pack refuses major 10, the pack shall not call `SyntaxFor` for it.
- **REQ-01 — Network failure:** IF the driver raises error 53 or 11001, or an inner `SocketException`, THEN the SQL Server pack shall return `connect-network-unreachable`.
- **REQ-01 — Connect timeout:** IF the driver raises error −2 while connecting, THEN the SQL Server pack shall return `connect-timeout`.
- **REQ-01 — Login failure:** IF the driver raises error 18456, THEN the SQL Server pack shall return `connect-auth-failed`.
- **REQ-01 — Unknown database:** IF the driver raises error 4060, THEN the SQL Server pack shall return `connect-database-not-found`.
- **REQ-01 — TLS failure:** IF an `AuthenticationException` is in the inner-exception chain, THEN the SQL Server pack shall return `connect-tls-failed` with the shared TLS hint.
- **REQ-01 — Other failure:** IF any other connect error occurs, THEN the SQL Server pack shall return `connect-driver-error`.
- **REQ-01 — Console picker:** WHEN this story ships, the console Connect sheet shall offer SQL Server with its example connection string and field hints.

## Invariants & Boundaries

- Binding invariants: `INV-7` (10 s connect bound), `INV-19` (no secret exposure)
- Must not change: the neutral connect endpoint of [E04 story 1](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md) and the pack contract of the core pipeline (implement them, do not fork them).
- Must not change: the 2008 detection for major version 10, which the [2008 Connect story](../../epic-gw-dialect-sql-server-2008/tickets/story-connect-sql-server-2008.md) owns.
- Out of scope: Analyze (story 1), read SQL (story 7), write SQL and errors (story 8).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 Capabilities | Mocked `11.0.7001.0`, `16.0.4135.4` and `17.0.1000.7` | 200; capabilities JSON equal to the `capabilities-2012plus.json` golden (every field of the [design table](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#capabilities-from-detectasync), 2012+ column: `maxParameters=2098`, `identityOverride=identity-insert`, `serverGeneration=2012+`) | Unit + API test (mocked driver) |
| REQ-01 Unsupported version | Mocked `9.00.5000` (2005) | 422 `server-version-unsupported`, message "SQL Server 2008 or later is required" | Unit |
| REQ-01 Major 10 before the 2008 pack, Major 10 message, No syntax for major 10 | Mocked `10.0.6556.0` (2008) and `10.50.6560.0` (2008 R2), with no 2008 variant registered | 422 `server-version-unsupported`, message "SQL Server 2012 or later is required"; `SyntaxFor` is never called | Unit |
| REQ-01 Connect errors | Mocked `SqlException` 53, 11001, −2, 18456, 4060; an `IOException` wrapping a `SocketException`; an inner `AuthenticationException`; error 50000 | `connect-network-unreachable` ×2, `connect-timeout`, `connect-auth-failed`, `connect-database-not-found`, `connect-network-unreachable`, `connect-tls-failed`, `connect-driver-error` | Unit (error mapper; `SqlException` built by reflection, digest C5) |
| REQ-01 TLS failure | The inner `AuthenticationException` case | Hint text: "Check `Encrypt` and `TrustServerCertificate`, and that the server supports TLS 1.2: SQL Server 2008 needs SP4 build 10.0.6547.0 or later, 2008 R2 needs SP3 build 10.50.6542.0 or later, 2012 and 2014 need the TLS 1.2 update builds of KB3135244. `Encrypt=false` does not avoid TLS, because the login is always encrypted" | Unit |
| REQ-01 Parse, forced settings, redaction; INV-7 | `Parse("Data Source=db;Initial Catalog=erp;User ID=u;Password=s3cret;Encrypt=Optional")` | Canonical string holds `Pool Blocking Period=NeverBlock`, `Connect Timeout=10`, `Application Name=beehexa.rdbms.gateway` and `Encrypt=Optional`; redacted string and `ToString()` show `Password=***` | Unit |
| REQ-01 Invalid string, allowlist | A string without `Initial Catalog`; `Integrated Security=true` on Linux; `AttachDBFilename=x` | 400 `connection-string-invalid`; 400 `connection-string-key-not-allowed` naming only the key, for the last two | Unit |
| REQ-01 Pool clear | Two failed opens in a row (mocked) | The second call fails fast with its own code; no pool-blocking delay | Unit |
| REQ-01 Console picker | Pick SQL Server in the Connect sheet and connect (mocked driver) | ✅ Connected with version 17.0 | Playwright |
| REQ-01 Real DB | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`; claims RD-SS-1, RD-SS-2): a good string and a wrong password on SQL Server 2022 or 2025; an unknown host and a closed port from a Linux host | Connected; wrong password → `connect-auth-failed`; unknown host and closed port → `connect-network-unreachable`. The test creates nothing; the report states that no cleanup was needed | Real-DB test (opt-in) |
| INV-19 | Logs and responses of every case | No password and no decrypted string | Log + response assertion |

Verify: POST `/api/v1/connect` with `dialect=sqlserver` against a mocked driver returning 17.0 returns `limitStyle=top` and `seekStyle=or-expanded`; 9.x and, until the 2008 Connect story ships, 10.x return `server-version-unsupported`; each mocked SqlClient error maps to its code.

## References

- parent — [epic-gw-dialect-sql-server](../epic-gw-dialect-sql-server.md), section Requirements
- design — [SQL Server 2012+ dialect design, Capabilities and Error map](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#capabilities-from-detectasync)
- design — [01 Parsing and redaction per driver](../../../../arch-data-gateway/detail-design/01-connections.md#parsing-and-redaction-per-driver), [01 Capabilities detection](../../../../arch-data-gateway/detail-design/01-connections.md#capabilities-detection)
- design — [13 dialect pack](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- design — [08 BFF and client, Connections](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections)
- design — [10 minimal API catalog](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md)
- research — [SQL Server 2012+ dialect digest](../../../../research-data-gateway/digests/dialect-sql-server.md) (C1–C5, C9)

## Notes

- Decision: 2026-12-14 (Decision P1). Moved from story 5 of the former epic R3.1 to story 6 of this pack, first in build order; checked against the core pack contract (`Factory`, `ClearPool`, every `Capabilities` field, the shared TLS hint, the inner `SocketException` network rule).
- Decision: 2026-12-14 (source: [01 Capabilities detection](../../../../arch-data-gateway/detail-design/01-connections.md#capabilities-detection)). Major ≥ 11 → `serverGeneration=2012+`; Azure SQL Database reports 12.x and follows that rule; no Azure-specific behaviour is in scope.
- Decision: 2026-12-14 (source: digest C2, C3). SqlClient 8.0.0 defaults `MultiSubnetFailover` and `UseOverallConnectTimeoutForPoolWait` to true; the pack does not force them.
- Decision: 2026-12-14 (Decision P3). `identityOverride=identity-insert`: [story 8](story-write-sql-sql-server.md) writes a supplied identity key under `SET IDENTITY_INSERT`.
- Decision: 2026-12-14 (user, UX basis in the initiative Notes). The console picker follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 Connections](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections).
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on mocked-driver tests; the real-DB case runs only on a DevOps environment the user designates and never blocks the story.
- Assumption: 2026-12-14 (build mechanics; 01 defines the allowlist rule but no SQL Server key list). Allowed keys: `Data Source`, `Initial Catalog`, `User ID`, `Password`, `Encrypt`, `TrustServerCertificate`, `HostNameInCertificate`, `ServerCertificate`, `Application Intent`, `MultiSubnetFailover`, `Failover Partner`, `Connect Retry Count`, `Connect Retry Interval`, `Packet Size`, `Workstation ID`, `Current Language`, `Pooling`, `Min Pool Size`, `Max Pool Size`, `Load Balance Timeout`, plus the forced keys and the builder synonyms (`Server`, `Database`, `UID`, `PWD`). Refused: `AttachDBFilename`, `User Instance`, and `Integrated Security` on Linux.
- Decision: 2026-12-14 (Decision Y10, user; closes the former open question on major-10 servers; [SQL Server version variants](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#version-variants)). Between this story and the [2008 Connect story](../../epic-gw-dialect-sql-server-2008/tickets/story-connect-sql-server-2008.md), a major-10 server (2008 / 2008 R2) returns 422 `server-version-unsupported` ("SQL Server 2012 or later is required") and `SyntaxFor` is never reached for it; the 2008 Connect story switches major 10 to `serverGeneration=2008`, and the 2008 Read SQL story adds `SqlServerSyntax.V2008`.
- Waits on core stories 1 and 7, E04 story 1 and MariaDB Connect because: `after = ["3.1", "3.7", "4.1", "13.6"]` (pack contract and registry, scripted ADO.NET doubles, neutral connect endpoint and Connect sheet, previous pack in Decision O1 order).
- Risk: medium — a wrong version rule or error mapping misleads developers at connect time but writes no data.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
