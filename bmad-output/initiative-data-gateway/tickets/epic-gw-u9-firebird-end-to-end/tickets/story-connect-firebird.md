---
id: 1
type: story
title: "Connect to Firebird"
parent: epic-gw-u9-firebird-end-to-end
covers: ["E09-REQ-01", "E09-REQ-05", "E09-REQ-06", "E09-REQ-07", "E09-REQ-08", "E09-REQ-19"]
okrs: []
invariants: ["INV-7", "INV-19", "INV-20", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/firebird.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-firebird.md"]
after: ["19.1", "19.2", "19.3", "19.4"]
refined: true
hitl: false
risk: medium
---

# Connect to Firebird

## Description

A developer tests a standard Firebird connection string, including an SQL Account database, and gets back the server version and the Firebird capabilities, or one categorized error that never shows the password. Firebird becomes the second dialect, after PostgreSQL, that a developer can pick and test in the Connect sheet (Decision Z3).

## Requirements

Rules, allowlist, detect query and capability values: [dialect design, Connect](../../../../arch-data-gateway/detail-design/dialects/firebird.md#connect).

- **E09-REQ-01 — Synonyms:** WHEN the Firebird pack parses a connection string, it shall resolve each key through the FirebirdClient 10.3.4 synonym table to its canonical name.
- **E09-REQ-01 — Forced settings:** WHEN the Firebird pack parses a connection string, it shall set `Connection Timeout=10`, `Application Name=beehexa.rdbms.gateway` and `Dialect=3`, overwriting given values.
- **E09-REQ-01 — Charset kept:** WHEN the connection string gives `Charset`, the Firebird pack shall keep the given value, including `NONE` for SQL Account databases.
- **E09-REQ-01 — Charset default:** WHEN the connection string gives no `Charset`, the Firebird pack shall set `Charset=UTF8`.
- **E09-REQ-01 — Pool key:** The Firebird pack shall write the canonical string with canonical key names in ordinal order, so key order and synonyms give one pool key.
- **E09-REQ-01 — Redaction:** The Firebird pack shall replace the `password` and `crypt key` values with `***` in the redacted string.
- **E09-REQ-01 — Detect:** WHEN a Firebird connection opens, the Firebird pack shall run the detect query with a 10 s command timeout and the caller's token.
- **E09-REQ-01 — Server version:** WHEN the detect query succeeds, the Firebird pack shall return the raw engine version text and its `major.minor.patch` version.
- **E09-REQ-01 — Capabilities:** WHEN the detect query succeeds, the Firebird pack shall return every capability value of the dialect design for the detected version variant.
- **E09-REQ-01 — Single returned row:** WHEN the engine is 3.x or 4.x, the Firebird pack shall report `returningRows` `single`.
- **E09-REQ-01 — Multiple returned rows:** WHEN the engine is 5.0 or later, the Firebird pack shall report `returningRows` `multiple`.
- **E09-REQ-01 — Identity on 3.x:** WHEN the engine is 3.x, the Firebird pack shall report identity override `None`, because 3.0 identity columns are `BY DEFAULT` only.
- **E09-REQ-01 — Identity on 4.0+:** WHEN the engine is 4.0 or later, the Firebird pack shall report identity override `OverridingSystemValue` (Decision P3).
- **E09-REQ-01 — Registration:** The Firebird pack shall register in the dialect registry as `firebird` with the `Connect` part.
- **E09-REQ-01 — Endpoint:** WHEN a developer posts a Firebird string to `POST /api/v1/connect`, the gateway shall return the version and Firebird capabilities from this pack.
- **E09-REQ-01 — Console:** WHEN a developer picks Firebird in the Connect sheet, the console shall show the Firebird example connection string and field hints.
- **E09-REQ-01 — Driver isolation:** The Firebird pack shall be the only project that references FirebirdSql.Data.FirebirdClient, pinned to 10.3.4.
- **E09-REQ-19 — Unparsable string:** IF the connection string cannot be parsed, THEN the Firebird pack shall reject it with `connection-string-invalid`.
- **E09-REQ-19 — Missing key:** IF `DataSource`, `Database` or `User` is missing, THEN the Firebird pack shall reject the string with `connection-string-invalid` naming the canonical key.
- **E09-REQ-07 — Disallowed key:** IF the string holds a key outside the allowlist, THEN the Firebird pack shall reject it with `connection-string-key-not-allowed`, naming keys, never values.
- **E09-REQ-07 — Dialect key:** IF the string sets `Dialect` to a value other than 3, THEN the Firebird pack shall reject it with `connection-string-key-not-allowed` naming `dialect`.
- **E09-REQ-05 — Old engine:** IF the engine major version is below 3, THEN the Firebird pack shall throw `server-version-unsupported`.
- **E09-REQ-06 — Dialect 1:** IF the database SQL dialect is not 3, THEN the Firebird pack shall throw `server-dialect-mismatch` with the dialect-1 reason of the dialect design.
- **E09-REQ-08 — Unreadable version:** IF the engine version text has no leading `major.minor`, THEN the Firebird pack shall throw `connect-driver-error`.
- **E09-REQ-08 — GDS map:** IF opening fails with an `FbException`, THEN the Firebird pack shall return the connect code of the first listed GDS number in its status vector.
- **E09-REQ-08 — Other driver error:** IF opening fails with any other `DbException`, THEN the Firebird pack shall return `connect-driver-error`.
- **E09-REQ-08 — Error number:** WHEN the Firebird pack maps a connect error, it shall put the first GDS number in the `providerErrorNumber` extension.
- **E09-REQ-08 — No secret:** WHEN the Firebird pack maps a connect error, it shall use the fixed registry text, never the driver message, the string or the password.
- **E09-REQ-08 — SQLSTATE:** WHEN the executor asks for the SQLSTATE of a Firebird error, the Firebird pack shall return `FbException.SQLSTATE`.

## Invariants & Boundaries

- Binding invariants: INV-7 (time bounds: connect timeout forced to 10 s; `CommandTimeout` key rejected), INV-19 (no secret exposure), INV-20 (one error registry), INV-26 (spec-first tests), INV-27 (real-database tests)
- Must not change: the neutral connect endpoint, the Connect sheet and the dialect picker of [story 19.3](../../epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md), which owns the registry lookup, `ClearPool` with one retry, the error envelope and "saves nothing".
- Must not change: the core pack contract and registry of [story 19.1](../../epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md); implement them, do not fork them.
- Must not change: the `connect-timeout` rule of the core executor ([story 19.2](../../epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md)): FirebirdClient reports its 10 s connect timer as `OperationCanceledException` (FB-20), so the pack adds no timeout handling.
- Follows: the PostgreSQL part of the same kind, [story 19.4 Developers test a PostgreSQL connection string from the Connect sheet](../../epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-postgresql-connection-string-from-the-connect-sheet.md) (Decision Z3).
- Out of scope: the Connect sheet itself (story 19.3; this story adds only the Firebird entry); Analyze, read SQL and write SQL of this pack (stories 25.2, 25.3, 25.4).

## Verification

Detect cases use the core `FakeDbConnection` (story 19.2) scripted for the detect query with `Rows([ENGINE_VERSION, SQL_DIALECT], …)`. Error cases build a real `FbException` with the `FbExceptionFactory` helper or use `FakeDbException` ([dialect design, Test helpers](../../../../arch-data-gateway/detail-design/dialects/firebird.md#test-helpers)).

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| CF-1 | Happy | Detect row `("5.0.1", 3)` | `DetectAsync` | `ProductVersion "5.0.1"`, `Version 5.0.1`; capabilities exactly as the dialect design with `ReturningRows = Multiple`, `IdentityOverride = OverridingSystemValue`; the fake recorded one execute of the detect query with timeout 10 |
| CF-2 | Edge | Detect rows `("3.0.12", 3)`, `("4.0.5", 3)`, `("6.0.0", 3)` | `DetectAsync` each | `ReturningRows = Single`, `Single`, `Multiple`; `IdentityOverride = None`, `OverridingSystemValue`, `OverridingSystemValue`; every other capability equal to CF-1 |
| CF-3 | Exceptional | Detect rows `("2.5.9", 3)`; `("5.0.1", 1)` | `DetectAsync` each | `GatewayException(server-version-unsupported)`; `GatewayException(server-dialect-mismatch)` with the dialect-1 reason |
| CF-4 | Exceptional | Detect rows `("garbage", 3)`; `(DBNull, 3)` | `DetectAsync` each | `GatewayException(connect-driver-error)` |
| CF-5 | Happy | `Server=db.local;Port=3050;Database=/data/sql.fdb;User=SYSDBA;Password=s3cret` | `Parse` | `Canonical` holds `connection timeout=10`, `application name=beehexa.rdbms.gateway`, `dialect=3`, `character set=UTF8` and the given keys, ordinal by key; `Redacted` holds `password=***` and no `s3cret` |
| CF-6 | Edge | CF-5 with the keys reordered and written as `Data Source`, `Initial Catalog`, `User ID`; then with `Charset=NONE`; then with `Connection Timeout=60` | `Parse` each | First: `Canonical` byte-equal to CF-5. Second: `character set=NONE` kept. Third: `connection timeout=10` |
| CF-7 | Exceptional | CF-5 plus `ServerType=1`; plus `Foo=1`; plus `Dialect=1`; plus `CommandTimeout=60`; plus `CryptKey=abc` | `Parse` each | `connection-string-key-not-allowed` naming `ServerType`, then `Foo`, then `dialect`, then `CommandTimeout`; the last one succeeds and `Redacted` shows `crypt key=***` |
| CF-8 | Exceptional | `Server=;=;;"`; CF-5 without `Database`; CF-5 without `User` | `Parse` each | `connection-string-invalid` (`target` `initial catalog`, then `user id` for the last two) |
| CF-9 | Happy | `FbException` with GDS `[335544721]`, `[335544472]`, `[335545106]`, `[335545064]`, `[335544344]`, `[335544734]`, `[335544375]` | `Map` each | `connect-network-unreachable`, `connect-auth-failed` ×2, `connect-tls-failed`, `connect-database-not-found` ×2, `connect-driver-error`; `providerErrorNumber` = the GDS number |
| CF-10 | Edge | `FbException` with GDS `[335544375, 335544721]` (secondary code); a `FakeDbException("x", null, 7)` | `Map` each | `connect-network-unreachable`; `connect-driver-error` with `providerErrorNumber 7` |
| CF-11 | Edge | `FbException` with SQLSTATE `08006` whose `DbException.SqlState` is null | `SqlStateOf` | `"08006"` |
| CF-12 | Contract (INV-19) | CF-5 to CF-10, the driver message `"… user SYSDBA password s3cret …"` set through `FirebirdErrorInfo` | `ToString()` of every `ParsedConnectionString`, `GatewayError` JSON, captured logs | No output contains `s3cret`, `abc` or the driver message |
| CF-13 | Contract | The story 19.3 endpoint with the Firebird pack registered and `FakeTargetConnectionFactory` (opens; detect row `("5.0.1", 3)`) | `POST /api/v1/connect` `{ dialect: "firebird", connectionString: CF-5 }` | 200; `serverVersion "5.0.1"`; `capabilities.limitStyle "fetch-first"`, `seekStyle "or-expanded"`, `returningRows "multiple"`, `upsertMatchesAnyUniqueKey false`; `redactedConnectionString` shows `connection timeout=10`, `character set=UTF8` and `password=***` |
| CF-14 | Contract | Architecture test | Run | Only the Firebird pack project references `FirebirdSql.Data.FirebirdClient`, pinned to 10.3.4; the registry lists `firebird` with `Connect` |
| CF-15 | Happy (console) | Console through the BFF; gateway with the Firebird pack registered and the mocked FirebirdClient (`FakeTargetConnectionFactory`, detect row `("5.0.1", 3)`); then detect row `("2.5.9", 3)` | On Connections, press **Connect**, pick Firebird in the dialect picker, paste the CF-5 string and press **Test**; then **Retry test** on the second script | The picker lists Firebird after PostgreSQL; the Firebird example string and field hints show; step 1 shows ✅ `Connected` with version 5.0.1 and the capabilities `limitStyle` `fetch-first` and `returningRows` `multiple`; the retry shows ❌ `server-version-unsupported` with the registry message; no screen shows `s3cret` |

| Requirement / invariant | Cases | Check method |
| --- | --- | --- |
| E09-REQ-01 (synonyms, forced settings, charset, pool key, redaction) | CF-5, CF-6, CF-7 (last input) | Unit |
| E09-REQ-01 (detect, server version, capabilities, variants, identity override) | CF-1, CF-2 | Unit (mocked driver) |
| E09-REQ-01 (registration, endpoint, driver isolation) | CF-13, CF-14 | API test (mocked driver) + architecture test |
| E09-REQ-01 (console) | CF-15 | Console (Playwright, mocked FirebirdClient) |
| E09-REQ-19 | CF-8 | Unit |
| E09-REQ-07 | CF-7 | Unit |
| E09-REQ-05, E09-REQ-06 | CF-3 | Unit (mocked driver) |
| E09-REQ-08 | CF-4, CF-9, CF-10, CF-11 | Unit (error mapper) |
| INV-7 | CF-6 (third input), CF-7 (`CommandTimeout`), CF-1 (detect timeout 10) | Unit |
| INV-19 | CF-12 | Unit + log assertion |
| INV-20 | CF-3, CF-4, CF-7 … CF-10: every code exists in the [error-code registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry) | Unit (registry lookup) |
| INV-26 | CF-1 … CF-15 run in the default test command with no database | CI |
| INV-27 | Claims RDB-C1 … RDB-C3 of the [dialect design](../../../../arch-data-gateway/detail-design/dialects/firebird.md#real-database-claims): opt-in `[Trait("Category","RealDb")]`, skipped by default, on the Real-DB claims list | Real-DB test (opt-in, designated environment) |

Verify: In the console, the Connect sheet lists Firebird, and **Test** on a Firebird string against a mocked FirebirdClient (engine 5.0.1, dialect 3) shows ✅ `Connected` with version 5.0.1 and the Firebird capabilities (`limitStyle` `fetch-first`, `returningRows` `multiple`); behind it, 2.5 returns `server-version-unsupported`, dialect 1 returns `server-dialect-mismatch`, and each mocked GDS failure maps to its own code without the secret.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/epic-gw-u9-firebird-end-to-end.md
- design — [Firebird dialect design, Connect](../../../../arch-data-gateway/detail-design/dialects/firebird.md#connect), [Error map](../../../../arch-data-gateway/detail-design/dialects/firebird.md#error-map--driver-error--registry-code), [Pack contracts, Connect members](../../../../arch-data-gateway/detail-design/dialects/firebird.md#connect-members-story-6)
- design — [01 parsing and redaction](../../../../arch-data-gateway/detail-design/01-connections.md#parsing-and-redaction-per-driver), [01 capabilities](../../../../arch-data-gateway/detail-design/01-connections.md#capabilities-detection)
- design — [10 error-code registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry)
- design — [13 dialect pack](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — [Firebird dialect digest](../../../../research-data-gateway/digests/dialect-firebird.md), claims FB-16, FB-17, FB-20, FB-23 … FB-25 and source S6
- story — [story 19.3, Developers test a connection string from the Connect sheet](../../epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md); [story 19.4, Developers test a PostgreSQL connection string from the Connect sheet](../../epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-postgresql-connection-string-from-the-connect-sheet.md)

## Notes

- Decision: 2026-12-14 (Decision P1). Split from the former R3 story 1 "Test a Firebird connection string": the Firebird parsing, detection, capabilities, connect error map and driver live here; the neutral endpoint stays in story 19.3.
- Decision: 2026-12-14 (source: old E04 story 1 re-slice and the validation report, Firebird row "wait cycle"). CF-13 is the Firebird case of the neutral connect endpoint of story 19.3, so CF-13 also checks the forced settings that the former AC1-14 checked.
- Decision: 2026-12-14 (source: dialects/firebird.md, Error map). GDS 335545064 `wirecrypt_incompatible` maps to `connect-tls-failed`: Firebird negotiates its own wire encryption, not TLS, and this is the closest registry code.
- Decision: 2026-12-14 (source: dialects/firebird.md, Connect). `ProductVersion` is the raw `ENGINE_VERSION` text; the pack does not read the server's implementation string.
- Decision: 2026-12-14 (P1 consolidation). Dialect-1 databases return `server-dialect-mismatch` (C-17); `connect-timeout` comes from the core executor and story 19.3 (C-11); `SqlStateOf` replaces the former timeout helper (C-12).
- Decision: 2026-12-14 (source: PRD scope table; digest S6, historical evidence from the deferred SQL Safety research). Firebird 5.0 is targeted first; SQL Account databases on Firebird 3.0 are supported.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on mocked-driver tests from the Firebird documentation. RDB-C1 … RDB-C3 go to the [Real-DB claims list](spike-real-db-verification.md) (C-15, story 25.6) and never block the story.
- Decision: 2026-12-14 (Decisions Z3 and Z4). PostgreSQL is the reference dialect; this Firebird Connect part follows story 19.4, the PostgreSQL part of the same kind, on the same core contracts. It is visible on its own, because the Connect sheet of story 19.3 exists: CF-15 is its console check.
- Decision: 2026-12-14 (architect r16; source: [08 Connect flow](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connect-flow-client-side-orchestration) step 1 row). The Connect stepper's step 1 summary shows the server version and the capabilities returned by `/connect`, as CF-15 checks; it is the only place, because step 1 saves nothing, and the [08 connection detail page](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#pages) lists no capabilities in release 1. Story 19.4 shows the PostgreSQL capabilities in the same summary.
- Risk: medium — a wrong parse or capability set breaks every Firebird connection test, but this story writes no customer data.
