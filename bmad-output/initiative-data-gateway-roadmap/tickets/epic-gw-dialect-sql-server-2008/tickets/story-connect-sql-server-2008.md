---
id: 6
type: story
title: "Connect to SQL Server 2008 and 2008 R2"
parent: "epic-gw-dialect-sql-server-2008"
covers: ["REQ-01"]
okrs: []
invariants: ["INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server-2008.md"]
after: ["14.6"]
refined: true
hitl: false
risk: high
---

# Connect to SQL Server 2008 and 2008 R2

## Description

A developer tests and saves a SQL Server 2008 or 2008 R2 connection and sees its version with an End of support notice that never blocks work. Capabilities keep every later compiler off 2012+ syntax, and a TLS failure explains which server builds support TLS 1.2.

## Requirements

- **REQ-01 — Shared provider:** WHEN a developer tests a 2008 connection string, the SQL Server pack shall apply the 2012+ parse, allowlist, forced settings and redaction rules.
- **REQ-01 — Version 10:** WHEN the major version is 10, the SQL Server pack shall accept the connection with `serverGeneration=2008`.
- **REQ-01 — Capabilities:** WHEN the major version is 10, the SQL Server pack shall return exactly the 2008 capabilities of the dialect design.
- **REQ-01 — Version boundary:** WHEN the major version is 11, the SQL Server pack shall return `serverGeneration=2012+` and no `serverNotice`.
- **REQ-01 — Lifecycle notice:** WHEN the major version is 10, the SQL Server pack shall report `serverNotice=end-of-support` in the connect response and the connection detail.
- **REQ-01 — Advisory notice:** The gateway shall not refuse or disable any operation because of `serverNotice`.
- **REQ-01 — Console badge:** WHEN a connection reports `end-of-support`, the console shall show the ⚠️ `End of support` badge on it.
- **REQ-01 — TLS failure:** IF the TLS handshake fails, THEN the SQL Server pack shall return `connect-tls-failed` with the shared hint that names the TLS 1.2 builds.

## Invariants & Boundaries

- Binding invariants: `INV-19` (no secret exposure)
- Must not change: the 2012+ connection provider and error mapper (extend them with the major-10 branch, do not fork them); the neutral connect endpoint of [E04 story 1](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md).
- Out of scope: Analyze (story 1), read SQL (story 7), write SQL and errors (story 8).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 Version 10, Capabilities, Lifecycle notice | Mocked `10.50.6000.34` and `10.0.6000.29` | 200; capabilities JSON equal to the `capabilities-2008.json` golden: the 2008 column of the [design table](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#capabilities-from-detectasync) (`serverGeneration=2008`, `supportsOffsetFetch=false`, `supportsSequences=false`, the 15 `disallowedFunctions`, `maxParameters=2098`, `identityOverride=identity-insert`, `serverNotice=end-of-support`) | Unit + API test (mocked driver) |
| REQ-01 Version boundary | Mocked `11.0.2100.60` (2012 RTM) | `serverGeneration=2012+`, no `serverNotice` | Unit |
| REQ-01 TLS failure | Mocked inner `AuthenticationException` | `connect-tls-failed` with the shared hint, which contains `10.0.6547.0`, `10.50.6542.0` and the `Encrypt=false` sentence | Unit (error mapper) |
| REQ-01 Console badge, Advisory notice | Connect a mocked 2008 server in the console | ✅ Connected with the ⚠️ End of support badge; no action disabled | Playwright |
| REQ-01 Shared provider | `Parse` of a 2008 connection string with a password | The 2012+ forced settings in the canonical string; `Password=***` in the redacted string | Unit |
| REQ-01 Real DB | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`; claims RD-SS08-1, RD-SS08-2): SqlClient 8.0.0 on a Linux host against 2008 R2 SP3 at build 10.50.6542.0 or later, with `Encrypt=Mandatory\|Optional` × `TrustServerCertificate=true\|false`; and, when provided, a build without the TLS 1.2 update. If 8.0.0 cannot connect, the same run tries SqlClient 7.1.x and 6.1.x | Each combination records opened yes/no, error number and handshake protocol; `DetectAsync` reports major 10 and `serverGeneration=2008`; the older build fails with `connect-tls-failed` in both `Encrypt` modes. The test creates nothing; the report states that no cleanup was needed | Real-DB test (opt-in) |
| INV-19 | Logs and responses of every case | No password and no decrypted string | Log + response assertion |

Verify: POST `/api/v1/connect` with a mocked driver returning 10.50 returns `serverGeneration=2008`, `limitStyle=top`, `supportsOffsetFetch=false` and the end-of-support notice; a mocked handshake failure returns `connect-tls-failed` with the hint naming the TLS 1.2 builds.

## References

- parent — [epic-gw-dialect-sql-server-2008](../epic-gw-dialect-sql-server-2008.md), section Requirements
- story — [Connect to SQL Server 2012 and later](../../epic-gw-dialect-sql-server/tickets/story-connect-sql-server.md) (shared provider, TLS hint text)
- design — [SQL Server 2008 dialect design, Differences from SQL Server 2012+](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#differences-from-sql-server-2012)
- design — [SQL Server 2012+ dialect design, Capabilities](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#capabilities-from-detectasync)
- design — [01 SQL Server 2008](../../../../arch-data-gateway/detail-design/01-connections.md#sql-server-2008-decision-n1-2026-12-14), [08 BFF and client, Connections](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections)
- research — [SQL Server 2008 / 2008 R2 dialect digest](../../../../research-data-gateway/digests/dialect-sql-server-2008.md) (D2, D4–D8)

## Notes

- Decision: 2026-12-14 (Decisions N1, P1). SQL Server 2008 is in the plan; the former parked spike SP-1 is this story, moved from story 6 of the former epic R3.1. Lifecycle sources: [2008](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008), [2008 R2](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008-r2).
- Decision: 2026-12-14 (Decisions O1, O2, N4). No real SQL Server 2008 environment exists. The real-DB case waits; the story is done on mocked-driver evidence. The plan contains no install task.
- Decision: 2026-12-14 (source: Real-DB claim RD-SS08-1 in the [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md)). The SP-1 driver matrix is the real-DB row above: SqlClient 8.0.0 × `Encrypt` × `TrustServerCertificate`; SqlClient 7.1.x and 6.1.x are tried only when 8.0.0 cannot connect.
- Decision: 2026-12-14 (source: [01 SQL Server 2008, Driver](../../../../arch-data-gateway/detail-design/01-connections.md#sql-server-2008-decision-n1-2026-12-14)). IF SqlClient 8.0.0 cannot open SQL Server 2008, THEN the fallback is to pin the newest working SqlClient line for the whole host, recorded in the spine; never a per-connection driver.
- Decision: 2026-12-14 (source: 2008 digest D4, D5, D8). The TLS hint is the one hint of the 2012+ Connect story: the version is unknown when the handshake fails, and `Encrypt=false` does not avoid TLS because the login is always encrypted.
- Decision: 2026-12-14 (Decision P3). `identityOverride=identity-insert`, as for 2012+; the [SQL Server 2008 R2 reference](https://learn.microsoft.com/en-us/previous-versions/sql/sql-server-2008-r2/ms188059(v=sql.105)) (accessed 2026-12-14) documents the same `SET IDENTITY_INSERT` syntax and permission.
- Decision: 2026-12-14 (user, UX basis in the initiative Notes). The End of support badge follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 Connections](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections).
- Waits on core stories 1 and 7, E04 story 1 and the 2012+ Connect story because: `after = ["3.1", "3.7", "4.1", "14.6"]`; the major-10 branch extends the 2012+ connection provider.
- Risk: high — SQL Server 2008 has no test environment and no Microsoft driver support statement, so a wrong capability or TLS rule fails every request on it.
- Extra check: compare the `capabilities-2008.json` golden field by field with the 2012+ golden; only the five fields listed in the [2008 design](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#differences-from-sql-server-2012) may differ.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
