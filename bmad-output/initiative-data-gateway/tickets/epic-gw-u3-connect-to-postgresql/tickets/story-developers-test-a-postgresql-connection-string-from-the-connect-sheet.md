---
id: 4
type: story
title: "Developers test a PostgreSQL connection string from the Connect sheet"
parent: epic-gw-u3-connect-to-postgresql
covers: ["E03-REQ-06"]
okrs: []
invariants: ["INV-7", "INV-18", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md"]
after: [1, 2, 3]
refined: true
hitl: false
risk: medium
---

# Developers test a PostgreSQL connection string from the Connect sheet

## Description

A developer picks PostgreSQL, the reference dialect (Decision Z3), in the console Connect sheet and presses **Connect**: step 1 (Test) shows a PostgreSQL 19 server (or a supported 18 or 12 server) with its version and capabilities, or one categorized failure with **Retry test**, and nothing is saved. This is the visible acceptance story of the U3 connect part: its console rows close stories 19.1, 19.2 and 19.3.

## Requirements

- **E03-REQ-06 — Allowlist first:** WHEN a connection string arrives, the PostgreSQL pack shall check every key against the allowlist before the Npgsql builder runs.
- **E03-REQ-06 — Refused key:** IF a key is outside the allowlist, THEN the PostgreSQL pack shall return 400 `connection-string-key-not-allowed` naming only the key.
- **E03-REQ-06 — Invalid string:** IF the string is unparsable or lacks `Host`, `Database` or `Username`, THEN the PostgreSQL pack shall return 400 `connection-string-invalid`.
- **E03-REQ-06 — Forced settings:** WHEN the PostgreSQL pack parses a string, it shall override `Timeout`, `Persist Security Info`, `Include Error Detail` and `Application Name` with the forced values.
- **E03-REQ-06 — Canonical string:** WHEN the PostgreSQL pack parses a string, it shall build the canonical string with its keys in ordinal order.
- **E03-REQ-06 — Redaction:** The PostgreSQL pack shall write the password as `***` in the redacted string.
- **E03-REQ-06 — Version:** WHEN the connection opens, the PostgreSQL pack shall read the leading `major[.minor]` digits of `SHOW server_version`, ignoring any distribution suffix.
- **E03-REQ-06 — Unsupported server:** IF the major version is below 12 or the version text has no leading digits, THEN the PostgreSQL pack shall return 422 `server-version-unsupported`.
- **E03-REQ-06 — Capabilities:** WHEN the major version is 12 or later, the PostgreSQL pack shall return the capability set of the PostgreSQL design.
- **E03-REQ-06 — Merge flag:** The PostgreSQL pack shall set `supportsMerge` to true only for major version 15 and later.
- **E03-REQ-06 — Auth failure:** IF the server answers SQLSTATE `28P01` or `28000`, THEN the PostgreSQL pack shall return `connect-auth-failed`.
- **E03-REQ-06 — Missing database:** IF the server answers SQLSTATE `3D000`, THEN the PostgreSQL pack shall return `connect-database-not-found`.
- **E03-REQ-06 — Network failure:** IF Npgsql wraps a `SocketException`, THEN the PostgreSQL pack shall return `connect-network-unreachable`.
- **E03-REQ-06 — Connect timeout:** IF Npgsql wraps a `TimeoutException` during the open, THEN the PostgreSQL pack shall return `connect-timeout`.
- **E03-REQ-06 — TLS failure:** IF Npgsql reports a failed SSL handshake, THEN the PostgreSQL pack shall return `connect-tls-failed`.
- **E03-REQ-06 — Other driver failure:** IF any other driver error ends the open, THEN the PostgreSQL pack shall return `connect-driver-error`.
- **E03-REQ-06 — Pool clear:** WHEN the connect endpoint retries after a connect-category failure, the PostgreSQL pack shall clear the Npgsql pool of that connection first.
- **E03-REQ-06 — Console:** WHEN a developer picks PostgreSQL in the Connect sheet, the console shall show the PostgreSQL example connection string and field hints.
- **E03-REQ-06 — Console result:** WHEN the PostgreSQL test returns 200, the console shall show step 1 ✅ `Done` with the server version and the capabilities.
- **E03-REQ-06 — Console failure:** IF the PostgreSQL test returns a categorized code, THEN the console shall show step 1 ❌ `Failed` with that code, its safe message and **Retry test**.
- **E03-REQ-06 — No secret out:** The PostgreSQL pack shall keep the password and every driver message out of responses and logs.

The allowlist, the forced values, the capability set and the error order are in the [PostgreSQL design, Connect](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#connect--parse-forced-settings-and-detection) and [Errors](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#errors).

## Invariants & Boundaries

- Binding invariants: INV-7 (time and size bounds: the 10 s connect timeout is forced here; the 30 s command timeout is the executor's), INV-18 (the test saves nothing), INV-19 (no secret exposure), INV-24 (console design)
- Must not change: the neutral connect endpoint and Connect sheet of [story 19.3](story-developers-test-a-connection-string-from-the-connect-sheet.md); the pack contracts of [story 19.1](story-define-neutral-contracts-and-registry.md) (implement them, do not fork them); the legacy service under `src/SimpleRDBMSRestfulAPI` (INV-25).
- Out of scope: Analyze PostgreSQL (story 20.2), read SQL (stories 21.7 and 22.2), write SQL and errors (story 23.3); save, retest and the other connection journeys (stories 19.5–19.9); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

Cases run on a scripted `FakeDbConnection` (the story 19.2 doubles) and the public Npgsql exception constructors. The console rows (AC6-10, AC6-12, AC6-13) run the console through the BFF against the gateway test host with the PostgreSQL pack over the mocked Npgsql driver; no database is involved.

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
| AC6-9 | Contract | The neutral connect endpoint with a connection whose first open throws the AC6-8 socket exception and whose second open succeeds | `POST /api/v1/connect` | The pack's pool clear called once by the endpoint (story 19.3), one retry, 200; a second failure returns 422 `connect-network-unreachable` |
| AC6-10 | Happy | Console: open the Connect sheet, pick PostgreSQL; the mocked Npgsql driver answers `19.0` | Press **Connect** (Playwright) | The example string and field hints show; step 1 shows 🔄 `Running` with elapsed time, then ✅ `Done` with version 19.0 and the capabilities (`limitStyle` `limit`, `seekStyle` `row-value`); the redacted string ends `Password=***` |
| AC6-12 | Exceptional | Console: the same sheet with a wrong password; the mocked Npgsql driver throws `PostgresException` `28P01` on open | Press **Connect** (Playwright) | Step 1 ❌ `Failed` with `connect-auth-failed` and "Login failed for the given user."; **Retry test** and **Edit** shown; later steps stay `Pending`; after a reload the Connections list shows no new row and the store spy saw no write |
| AC6-13 | Happy | Console: open the dialect picker | Inspect the list (Playwright) | PostgreSQL first and selectable; Firebird second with `Arrives in U9` and submit blocked; no SAP SQL Anywhere, MySQL, MariaDB, SQL Server or Oracle entry |
| AC6-11 | Contract (INV-19) | Every case above with the sentinel `s3cret` as password and in each driver message | Inspect responses and log records | No sentinel, no driver message and no decrypted string appears |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E03-REQ-06 Allowlist first, Refused key, Invalid string | AC6-6, AC6-7 | Key names only; parse errors; builder not reached for a refused key | Unit + API test (mocked driver) |
| E03-REQ-06 Forced settings, Canonical string, Redaction | AC6-4, AC6-5 | Canonical, forced and redacted | Unit |
| E03-REQ-06 Version, Unsupported server, Capabilities, Merge flag | AC6-1 … AC6-3 | Capabilities per version; `server-version-unsupported` below 12 | Unit + API test (mocked driver) |
| E03-REQ-06 Auth failure … Other driver failure | AC6-8 | One code per wrapped failure | Unit (error mapper) |
| E03-REQ-06 Pool clear | AC6-9 | One pool clear and one retry | API test (mocked driver) |
| E03-REQ-06 Console, Console result; closes story 19.1 (registry resolves `postgresql`) and story 19.3 UI1-1 | AC6-10 | Step 1 ✅ `Done` with version 19.0 and capabilities | Console (Playwright), mocked Npgsql driver |
| E03-REQ-06 Console failure, INV-18; closes story 19.2 (open classification) and story 19.3 UI1-2 | AC6-12 | Step 1 ❌ `connect-auth-failed` with **Retry test**; nothing saved | Console (Playwright), mocked Npgsql driver |
| Closes story 19.3 UI1-3 (dialect picker) | AC6-13 | PostgreSQL selectable, Firebird `Arrives in U9`, no roadmap dialect | Console (Playwright) |
| INV-24 | PostgreSQL entry of the Connect sheet build | Only `@beehexa/shadcn-vue` components; steiger and the design-system check pass | CI lint |
| INV-7 | AC6-4, AC6-5 | `Timeout=10` forced over any user value | Unit |
| INV-19, E03-REQ-06 No secret out | AC6-11 | No secret or driver message in responses or logs | Log + response assertion |
| E03-REQ-06 (real DB) | Real-DB claim R7-PG-1 in the [Real-DB claims list](../../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#1--postgresql) (story 25.6): opt-in `[Trait("Category","RealDb")]`, only on a DevOps environment the user designates; good string, wrong password and missing database on PostgreSQL 19 first, then 18 and 12 when provided | 200 / `connect-auth-failed` / `connect-database-not-found`; each `SHOW server_version` text parses; the test creates nothing, and the report confirms no object was left | Real-DB test (opt-in, non-blocking) |

Verify: In the console, pick PostgreSQL in the Connect sheet and press **Connect** against the mocked Npgsql driver answering `19.0`: step 1 shows ✅ `Done` with version 19.0 and the capabilities; a wrong password shows ❌ `connect-auth-failed` with **Retry test**, and the Connections list gains no row.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md, sections [Connect — parse, forced settings and detection](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#connect--parse-forced-settings-and-detection) and [Errors](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#errors)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md, sections [Parsing and redaction per driver](../../../../arch-data-gateway/detail-design/01-connections.md#parsing-and-redaction-per-driver) and [Capabilities detection](../../../../arch-data-gateway/detail-design/01-connections.md#capabilities-detection)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md, sections [Connections](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections) and [Connect flow](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connect-flow-client-side-orchestration)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md, section [Error-code registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md, section [Dialect pack](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md, claims NP-06, NP-07, NP-09, NP-11, PG-16 ([digest](../../../../research-data-gateway/digests/dialect-postgresql.md))
- sibling — [story 19.3](story-developers-test-a-connection-string-from-the-connect-sheet.md) (neutral connect endpoint, Connect sheet), [story 19.1](story-define-neutral-contracts-and-registry.md) (pack contracts, written in [13a Dialect pack contract](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#dialect-pack-contract) and [13a Dialect registry](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#dialect-registry)), [story 19.2](story-open-target-connections-and-classify-open-failures.md) (open classification, scripted ADO.NET doubles)

## Notes

- Decision: 2026-12-14 (Decision P1). The story takes the PostgreSQL specifics of the former R3 story "Test a PostgreSQL connection string" unchanged, apart from the pack interface names (old E11 story 6, "Connect to PostgreSQL").
- Decision: 2026-12-14 (Decision Z3). PostgreSQL is the reference dialect and the first release-1 pack; Firebird follows in U9 ([story 25.1](../../epic-gw-u9-firebird-end-to-end/tickets/story-connect-firebird.md)). The story no longer waits on another pack's Connect part.
- Decision: 2026-12-14 (Decision Z4). Retitled from "Connect to PostgreSQL": this is the visible acceptance story of the U3 connect part. Stories 19.1, 19.2 and 19.3 are accepted through its console rows AC6-10, AC6-12 and AC6-13 on the PostgreSQL pack with the mocked Npgsql driver, never on the fake pack.
- Decision: 2026-12-14 (Decision P3, user; items U2 and U3). PostgreSQL 19 (released 2026-11-19; [versioning policy](https://www.postgresql.org/support/versioning/) and [19 release notes](https://www.postgresql.org/docs/19/release-19.html), accessed 2026-12-14) is the first acceptance target: AC6-1, AC6-10 and claim R7-PG-1 name 19 first. 18 and 12 remain supported variants, and 12 stays the minimum. `identityOverride=OverridingSystemValue` is part of the capability set.
- Decision: 2026-12-14 (source: [PostgreSQL design, Connect](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#connect--parse-forced-settings-and-detection); digest NP-06, NP-07, NP-11). Checked against the core pack contracts: Npgsql wraps socket, timeout and TLS failures, so the error map reads the inner exception; the allowlist runs before the Npgsql builder, which throws on an unknown key; the canonical string sorts keys because the builder keeps the input order; `maxParameters` is 65,535; `Log Parameters` is refused for INV-19; the pool clear is the core `IConnectionProvider.ClearPool` member. The intent and the public behaviour are unchanged.
- Decision: 2026-12-14 (user, UX basis). The console part of this story (the PostgreSQL entry of the Connect sheet dialect picker) follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 BFF and client](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connect-flow-client-side-orchestration).
- Decision: 2026-12-14 (Decisions N4 and O2). Built and accepted on mocked-driver tests from the PostgreSQL and Npgsql documentation; the real-DB case is claim R7-PG-1, runs only on a DevOps environment the user designates, reports its cleanup and never blocks the story (INV-26, INV-27).
- Assumption: a version text without leading digits returns `server-version-unsupported` rather than `connect-driver-error`, because the gateway cannot prove the server meets the minimum.
- Assumption: `SSL Mode` stays user-controlled (Npgsql default `Prefer`, web-r2-1 C17); certificate file keys are refused because they name files on the gateway host.
- Waits on 19.1 because: the pack implements the core connection-provider and error-mapper contracts and registers with the core registry.
- Waits on 19.2 because: the mocked-driver cases run on the scripted ADO.NET doubles (finding A4).
- Waits on 19.3 because: AC6-9, AC6-10, AC6-12 and AC6-13 run through the neutral connect endpoint and the console Connect sheet.
- Risk: medium — a wrong allowlist or error map would let a PostgreSQL connection use unsafe settings or show developers a misleading connect error.
