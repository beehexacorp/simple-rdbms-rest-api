---
id: 6
type: story
title: "Connect to PostgreSQL"
parent: "epic-gw-dialect-postgresql"
covers: ["REQ-01"]
okrs: []
invariants: ["INV-7", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md"]
after: ["3.1", "3.7", "4.1", "10.6"]
refined: true
hitl: false
risk: medium
---

# Connect to PostgreSQL

## Description

A developer tests a PostgreSQL connection string from the console Connect sheet, and a PostgreSQL 19 server (or a supported 18 or 12 server) is recognized with its capabilities. A bad string, an unsupported server or a failed connect returns its categorized error without exposing the secret.

## Requirements

- **REQ-01 — Allowlist first:** WHEN a connection string arrives, the PostgreSQL pack shall check every key against the allowlist before the Npgsql builder runs.
- **REQ-01 — Refused key:** IF a key is outside the allowlist, THEN the PostgreSQL pack shall return 400 `connection-string-key-not-allowed` naming only the key.
- **REQ-01 — Invalid string:** IF the string is unparsable or lacks `Host`, `Database` or `Username`, THEN the PostgreSQL pack shall return 400 `connection-string-invalid`.
- **REQ-01 — Forced settings:** WHEN the PostgreSQL pack parses a string, it shall override `Timeout`, `Persist Security Info`, `Include Error Detail` and `Application Name` with the forced values.
- **REQ-01 — Canonical string:** WHEN the PostgreSQL pack parses a string, it shall build the canonical string with its keys in ordinal order.
- **REQ-01 — Redaction:** The PostgreSQL pack shall write the password as `***` in the redacted string.
- **REQ-01 — Version:** WHEN the connection opens, the PostgreSQL pack shall read the leading `major[.minor]` digits of `SHOW server_version`, ignoring any distribution suffix.
- **REQ-01 — Unsupported server:** IF the major version is below 12 or the version text has no leading digits, THEN the PostgreSQL pack shall return 422 `server-version-unsupported`.
- **REQ-01 — Capabilities:** WHEN the major version is 12 or later, the PostgreSQL pack shall return the capability set of the PostgreSQL design.
- **REQ-01 — Merge flag:** The PostgreSQL pack shall set `supportsMerge` to true only for major version 15 and later.
- **REQ-01 — Auth failure:** IF the server answers SQLSTATE `28P01` or `28000`, THEN the PostgreSQL pack shall return `connect-auth-failed`.
- **REQ-01 — Missing database:** IF the server answers SQLSTATE `3D000`, THEN the PostgreSQL pack shall return `connect-database-not-found`.
- **REQ-01 — Network failure:** IF Npgsql wraps a `SocketException`, THEN the PostgreSQL pack shall return `connect-network-unreachable`.
- **REQ-01 — Connect timeout:** IF Npgsql wraps a `TimeoutException` during the open, THEN the PostgreSQL pack shall return `connect-timeout`.
- **REQ-01 — TLS failure:** IF Npgsql reports a failed SSL handshake, THEN the PostgreSQL pack shall return `connect-tls-failed`.
- **REQ-01 — Other driver failure:** IF any other driver error ends the open, THEN the PostgreSQL pack shall return `connect-driver-error`.
- **REQ-01 — Pool clear:** WHEN R3 retries after a connect-category failure, the PostgreSQL pack shall clear the Npgsql pool of that connection first.
- **REQ-01 — Console:** WHEN a developer picks PostgreSQL in the Connect sheet, the console shall show the PostgreSQL example connection string and field hints.
- **REQ-01 — No secret out:** The PostgreSQL pack shall keep the password and every driver message out of responses and logs.

The allowlist, the forced values, the capability set and the error order are in the [PostgreSQL design, Connect](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#connect--parse-forced-settings-and-detection) and [Errors](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#errors).

## Invariants & Boundaries

- Binding invariants: INV-7 (time and size bounds: the 10 s connect timeout is forced here; the 30 s command timeout is the executor's), INV-19 (no secret exposure)
- Must not change: the neutral connect endpoint and Connect sheet of [R3 story 1](../../epic-gw-r3-connections/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md); the pack contracts of the [core pipeline](../../epic-gw-core-pipeline/epic-gw-core-pipeline.md) (implement them, do not fork them); the legacy service under `src/SimpleRDBMSRestfulAPI`.
- Out of scope: Analyze (story 1), read SQL (story 7), write SQL and errors (story 8); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

Cases run on a scripted `FakeDbConnection` (core story 7 doubles) and the public Npgsql exception constructors.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC6-1 | Happy | A connection that opens and answers `SHOW server_version` with `19.0` | `DetectAsync` | `ServerInfo("19.0", 19.0, caps)`; `caps` equal the design capability table with `supportsMerge=true` and `identityOverride=OverridingSystemValue`; the API returns 200 with `serverVersion=19.0` |
| AC6-2 | Edge | Answers `18.1 (Debian 18.1-1.pgdg13+1)`; `18.7`; `12.22`; `14.25` | `DetectAsync` each | Versions 18.1, 18.7, 12.22 and 14.25 accepted; `supportsMerge` false for 12.22 and 14.25, true for 18.x; every other capability equal to AC6-1 |
| AC6-3 | Exceptional | Answers `11.22`; answers `devel` | `DetectAsync` each | `GatewayException(server-version-unsupported)`, 422 |
| AC6-4 | Happy | `Host=db;Database=erp;Username=gw;Password=s3cret` and the same keys in reverse order | `Parse` each | Equal `Canonical` strings with keys in ordinal order holding `Timeout=10`, `Persist Security Info=False`, `Include Error Detail=False` and `Application Name=beehexa.rdbms.gateway`; `Redacted` ends `Password=***`; `ToString()` returns the redacted string |
| AC6-5 | Edge | `…;Include Error Detail=true;Timeout=60` | `Parse` | Both overridden: `Include Error Detail=False`, `Timeout=10` |
| AC6-6 | Exceptional | `…;Foo=1`; `…;Log Parameters=true`; `…;Options=-c search_path=x` | `Parse` each | `GatewayException(connection-string-key-not-allowed)` naming `Foo`, `Log Parameters` and `Options` respectively; no value in the message; the Npgsql builder is never called |
| AC6-7 | Exceptional | `Host=db;Database` (no `=`); a string without `Username` | `Parse` each | `GatewayException(connection-string-invalid)` for each |
| AC6-8 | Exceptional | `Map` given `PostgresException` `28P01`, `28000`, `3D000`; `NpgsqlException("Failed to connect to 10.0.0.5:5432", SocketException(11001))`; `NpgsqlException("Failed to connect", TimeoutException)`; `NpgsqlException("Exception while performing SSL handshake", AuthenticationException)`; `PostgresException` `53300` | `Map` each | `connect-auth-failed` (twice); `connect-database-not-found`; `connect-network-unreachable`; `connect-timeout`; `connect-tls-failed`; `connect-driver-error` |
| AC6-9 | Contract | The neutral connect endpoint with a connection whose first open throws the AC6-8 socket exception and whose second open succeeds | `POST /api/v1/connect` | The pack's pool clear called once by R3, one retry, 200; a second failure returns 422 `connect-network-unreachable` |
| AC6-10 | Happy | Console: pick PostgreSQL in the Connect sheet and test against the mocked driver | Playwright | The example string and field hints show; ✅ Connected with version 19.0 |
| AC6-11 | Contract (INV-19) | Every case above with the sentinel `s3cret` as password and in each driver message | Inspect responses and log records | No sentinel, no driver message and no decrypted string appears |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 Allowlist first, Refused key, Invalid string | AC6-6, AC6-7 | Key names only; parse errors; builder not reached for a refused key | Unit + API test (mocked driver) |
| REQ-01 Forced settings, Canonical string, Redaction | AC6-4, AC6-5 | Canonical, forced and redacted | Unit |
| REQ-01 Version, Unsupported server, Capabilities, Merge flag | AC6-1 … AC6-3 | Capabilities per version; `server-version-unsupported` below 12 | Unit + API test (mocked driver) |
| REQ-01 Auth failure … Other driver failure | AC6-8 | One code per wrapped failure | Unit (error mapper) |
| REQ-01 Pool clear | AC6-9 | One pool clear and one retry | API test (mocked driver) |
| REQ-01 Console | AC6-10 | Console connects a PostgreSQL connection | Playwright (mocked driver) |
| INV-7 | AC6-4, AC6-5 | `Timeout=10` forced over any user value | Unit |
| INV-19, REQ-01 No secret out | AC6-11 | No secret or driver message in responses or logs | Log + response assertion |
| REQ-01 (real DB) | Real-DB claim R7-PG-1 in the [Real-DB claims list](../../epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md#3--postgresql): opt-in `[Trait("Category","RealDb")]`, only on a DevOps environment the user designates; good string, wrong password and missing database on PostgreSQL 19 first, then 18 and 12 when provided | 200 / `connect-auth-failed` / `connect-database-not-found`; each `SHOW server_version` text parses; the test creates nothing, and the report confirms no object was left | Real-DB test (opt-in, non-blocking) |

Verify: POST /api/v1/connect with `dialect=postgresql` against a mocked driver answering `19.0` returns PostgreSQL capabilities, 18 and 12 are accepted, refused keys are named before the Npgsql builder runs, each wrapped Npgsql failure maps to its code without the secret, and the console Connect sheet connects a PostgreSQL connection.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-dialect-postgresql/epic-gw-dialect-postgresql.md, section Requirements ([epic](../epic-gw-dialect-postgresql.md))
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md, sections [Connect — parse, forced settings and detection](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#connect--parse-forced-settings-and-detection) and [Errors](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#errors)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md, sections [Parsing and redaction per driver](../../../../arch-data-gateway/detail-design/01-connections.md#parsing-and-redaction-per-driver) and [Capabilities detection](../../../../arch-data-gateway/detail-design/01-connections.md#capabilities-detection)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md, sections [Connections](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections) and [Connect flow](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connect-flow-client-side-orchestration)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md, section [Error-code registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md, section [Dialect pack](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md, claims NP-06, NP-07, NP-09, NP-11, PG-16 ([digest](../../../../research-data-gateway/digests/dialect-postgresql.md))
- sibling — [R3 story 1](../../epic-gw-r3-connections/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md) (neutral connect endpoint, Connect sheet), [core story 1](../../epic-gw-core-pipeline/tickets/story-define-neutral-contracts-and-registry.md) (pack contracts, written in [13a Dialect pack contract](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#dialect-pack-contract) and [13a Dialect registry](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#dialect-registry)), [core story 7](../../epic-gw-core-pipeline/tickets/story-execute-compiled-commands.md) (scripted ADO.NET doubles)

## Notes

- Decision: 2026-12-14 (Decisions O1 and P1). PostgreSQL is third in the dialect order. This story keeps id 6 (formerly "Connect to Firebird", whose Firebird content moved to the [Firebird pack](../../epic-gw-dialect-firebird/epic-gw-dialect-firebird.md)) and takes the PostgreSQL specifics of the former R3 story "Test a PostgreSQL connection string" unchanged, apart from the pack interface names.
- Decision: 2026-12-14 (Decision P3, user; U2 and U3). PostgreSQL 19 (released 2026-11-19; [versioning policy](https://www.postgresql.org/support/versioning/) and [19 release notes](https://www.postgresql.org/docs/19/release-19.html), accessed 2026-12-14) is the first acceptance target: AC6-1, AC6-10 and claim R7-PG-1 name 19 first. 18 and 12 remain supported variants, and 12 stays the minimum. `identityOverride=OverridingSystemValue` is part of the capability set.
- Decision: 2026-12-14 (source: [PostgreSQL design, Connect](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#connect--parse-forced-settings-and-detection); digest NP-06, NP-07, NP-11). Checked against the core pack contracts: Npgsql wraps socket, timeout and TLS failures, so the error map reads the inner exception; the allowlist runs before the Npgsql builder, which throws on an unknown key; the canonical string sorts keys because the builder keeps the input order; `maxParameters` is 65,535; `Log Parameters` is refused for INV-19; the pool clear is the core `IConnectionProvider.ClearPool` member. The intent and the public behaviour are unchanged.
- Decision: 2026-12-14 (user, UX basis). The console part of this story (the PostgreSQL entry of the Connect sheet dialect picker) follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 BFF and client](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connect-flow-client-side-orchestration).
- Decision: 2026-12-14 (Decisions N4 and O2). Built and accepted on mocked-driver tests from the PostgreSQL and Npgsql documentation; the real-DB case is claim R7-PG-1, runs only on a DevOps environment the user designates, reports its cleanup and never blocks the story (INV-26, INV-27).
- Assumption: a version text without leading digits returns `server-version-unsupported` rather than `connect-driver-error`, because the gateway cannot prove the server meets the minimum.
- Assumption: `SSL Mode` stays user-controlled (Npgsql default `Prefer`, web-r2-1 C17); certificate file keys are refused because they name files on the gateway host.
- Waits on "3.1" because: the pack implements the core connection-provider and error-mapper contracts and registers with the core registry.
- Waits on "3.7" because: the mocked-driver cases run on the core story 7 scripted ADO.NET doubles (finding A4).
- Waits on "4.1" because: AC6-9 and AC6-10 run through the neutral connect endpoint and the console Connect sheet of R3 story 1.
- Waits on "10.6" because: Decision O1 orders each pack part after the previous pack's same part (SAP SQL Anywhere Connect).
- Risk: medium — a wrong allowlist or error map would let a PostgreSQL connection use unsafe settings or show developers a misleading connect error.
