---
id: 6
type: story
title: "Connect to Oracle"
parent: "epic-gw-dialect-oracle"
covers: ["REQ-01"]
okrs: []
invariants: ["INV-19", "INV-7"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/oracle.md"]
after: []
refined: false
hitl: false
risk: medium
---

# Connect to Oracle

## Description

A developer tests and saves an Oracle connection through ODP.NET Core 23.26.401; the gateway reads the server version from the driver and returns Oracle capabilities, latest (Oracle AI Database 26ai) first.

## Requirements

- **REQ-01 — Shared connect contract:** The pack shall implement `IConnectionProvider.Parse`, `IConnectionProvider.DetectAsync` (→ `ServerInfo` and `Capabilities`) and the connect part of `IErrorMapper` ([13 dialect pack](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)) behind the neutral connect endpoint of [R3 story 1](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md): unparsable string → 400 `connection-string-invalid`; key outside the dialect allowlist → 400 `connection-string-key-not-allowed` (key names only); forced settings applied; canonical string used as the pool key; secrets redacted as `***`; a connect-category failure calls `ClearPool` and retries once; `/api/v1/connect` saves nothing and starts nothing.
- **REQ-01 — Console:** The Connections page dialect picker shall enable this dialect with its example connection string and field hints; the Connect stepper, list status badge and Retest work unchanged.
- **REQ-01 — Builder and settings:** The gateway shall parse with `OracleConnectionStringBuilder` (Oracle.ManagedDataAccess.Core 23.26.401), require `Data Source` and `User Id`, redact `Password`, and force `Connection Timeout=10` and `Persist Security Info=false`.
- **REQ-01 — Version:** WHEN connected, the gateway shall read `OracleConnection.ServerVersion` (no catalog privilege needed); IF the major version is below 12, THEN 422 `server-version-unsupported` (`FETCH FIRST` needs 12c).
- **REQ-01 — Capabilities:** The gateway shall return `limitStyle=fetch-first`, `seekStyle=or-expanded` (row-value ranges raise ORA-01796), `supportsReturning=false` (`RETURNING INTO` deferred; re-select by PK), `supportsNullsOrdering=true`, `identifierQuote="\""`, `parameterPrefix=":"`, `bindByName=true`.
- **REQ-01 — Errors:** The pack's `IErrorMapper` shall map ORA-01017 → `connect-auth-failed`, ORA-12514 / ORA-12154 → `connect-database-not-found`, ORA-12541 / ORA-12543 → `connect-network-unreachable`, ORA-12170 → `connect-timeout`, ORA-29024 / ORA-28860 → `connect-tls-failed`, others → `connect-driver-error`.

## Invariants & Boundaries

- Binding invariants (placeholder, set when Oracle is refined): `INV-19` (no secret exposure), `INV-7` (time and size bounds)
- Must not change: the legacy service under `src/SimpleRDBMSRestfulAPI`; the neutral connect endpoint of R3 story 1 and the pack contract of the core pipeline (implement them, do not fork them).
- Out of scope: Analyze (story 1), read SQL (story 7) and write SQL and errors (story 8) of this pack; audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 | Mocked `ServerVersion = 23.26.0.0.0` | 200; capabilities as listed | Unit + API test (mocked driver) |
| REQ-01 | Mocked `11.2.0.4.0` | 422 `server-version-unsupported` | Unit |
| REQ-01 | Mocked `OracleException` 1017 / 12514 / 12541 / 12170 / 29024 | Codes as mapped; no secret | Unit (error mapper) |
| REQ-01 | Console: pick Oracle and Connect (mocked driver) | ✅ Connected with version 23.26 | Playwright |
| REQ-01 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test): good string and wrong service name on an Oracle server | Connected; wrong service → `connect-database-not-found`; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported | Real-DB test (opt-in) |
| INV-19 | Logs and responses of every case | No password or decrypted string | Log + response assertion |

Verify: POST /api/v1/connect with `dialect=oracle` against a mocked driver reporting 23.26 returns `limitStyle=fetch-first`, `parameterPrefix=:`; 11.2 returns `server-version-unsupported`; each mocked ORA error maps to its code; the console picker connects an Oracle connection.

## References

- parent — [epic-gw-dialect-oracle](../epic-gw-dialect-oracle.md), section Requirements
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- design — [Oracle dialect design](../../../../arch-data-gateway/detail-design/dialects/oracle.md)
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md)
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md)

## Notes

- Targeted first: Oracle AI Database 26ai (23.26 line, decision 2026-12-12).
- Ignored for now by user decision O1 (2026-12-14); not refined or scheduled until the user brings it back. The content above is kept as a placeholder from the earlier refinement; `refined` is false so the board does not offer it.
- Unknown: Oracle is ignored for now (Decision O1, 2026-12-14); does the user bring Oracle back into the plan?
- Decision: 2026-12-14 (Decisions N4 and O2). When Oracle returns: built on mocked-driver tests from the Oracle documentation; the real-DB case runs only on a DevOps-provided environment designated by the user.
- Decision: 2026-12-14 (Decision P1). Moved from story 7 of the former epic `epic-gw-r3-1-connect-dialects` (R3.1, folded into the dialect pack epics) to story 6 of the Oracle dialect pack, first in build order. Content unchanged apart from the pack interface names (`IConnectionProvider`, `IErrorMapper` instead of `IDialect` and the error classifier) and REQ labels, so `refined` stays `false`. Waits on [core story 1](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md) (pack contract and registry) and [R3 story 1](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md) (neutral connect endpoint); standalone boards cannot declare cross-epic `after`; verify before starting. Oracle stays ignored (Decision O1).
- Correction (2026-12-14): the board now pins this story `after` core stories 1 and 7 and R3 story 1, as the other packs' Connect stories, so `tickets.py next` does not offer it while Oracle is ignored.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
