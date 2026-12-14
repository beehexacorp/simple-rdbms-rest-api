---
id: 3
type: story
title: "Developers test a connection string from the Connect sheet"
parent: epic-gw-u3-connect-to-postgresql
covers: ["E03-REQ-03", "E03-REQ-04", "E03-REQ-05"]
okrs: []
invariants: ["INV-7", "INV-18", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: ["17.2", 1, 2]
refined: true
hitl: false
risk: medium
---

# Developers test a connection string from the Connect sheet

## Description

A developer picks PostgreSQL in the console Connect sheet, presses **Connect** and sees step 1 of the stepper end ✅ with the server version or ❌ with one categorized reason, while the gateway saves nothing. The endpoint stays dialect-neutral; it is accepted in the console on PostgreSQL through story 19.4, and Firebird arrives in U9.

## Requirements

- **E03-REQ-03 — Connect:** WHEN a parsable string is posted with a `dialect` whose pack has the `Connect` part, the gateway shall return 200 `ConnectResultDto` with version and capabilities.
- **E03-REQ-03 — Request validation:** IF `dialect` or `connectionString` is missing or blank, THEN the gateway shall return 400 `validation-failed` naming each missing field.
- **E03-REQ-03 — Unsupported dialect:** IF the registry cannot resolve the `Connect` part of the dialect, THEN the gateway shall return 400 `dialect-not-supported`.
- **E03-REQ-03 — Parse:** IF the pack's `Parse` throws a `GatewayException`, THEN the gateway shall return 400 with that exception's code.
- **E03-REQ-03 — Rejected keys:** WHEN the pack rejects keys, the gateway shall list only the rejected key names in the `keys` extension.
- **E03-REQ-03 — Complete:** WHEN `DetectAsync` returns the server info, the gateway shall call the pack's `Complete` once on the same open connection.
- **E03-REQ-03 — Completed preview:** The gateway shall return the redacted form of the completed string as `redactedConnectionString`.
- **E03-REQ-03 — No Complete on failure:** IF the open or the detect fails, THEN the gateway shall skip the `Complete` call.
- **E03-REQ-03 — Open budget (INV-7):** The gateway shall bound `OpenAsync` by a 10 s budget beside the pack's forced driver connect timeout.
- **E03-REQ-03 — Detect budget:** The gateway shall bound `DetectAsync` by a 30 s budget.
- **E03-REQ-03 — Budget expiry:** IF either budget expires, THEN the gateway shall answer `connect-timeout`.
- **E03-REQ-03 — Driver connect timer:** IF `OpenAsync` throws `OperationCanceledException` while the request token is alive, THEN the gateway shall classify the failure as `connect-timeout`.
- **E03-REQ-03 — Other open error:** IF `OpenAsync` throws any other non-database exception, THEN the gateway shall return the pack's `MapOther` code, else `connect-driver-error`.
- **E03-REQ-03 — Categorized failure:** IF `OpenAsync` or `DetectAsync` throws a `DbException`, THEN the gateway shall return 422 with the one code from the pack's error mapper.
- **E03-REQ-03 — Pack failure codes:** IF `DetectAsync` or the provider factory throws a `GatewayException`, THEN the gateway shall return 422 with that code unchanged.
- **E03-REQ-03 — Retry once:** IF the first attempt fails with `connect-network-unreachable`, `connect-timeout` or `connect-tls-failed`, THEN the gateway shall clear the pool and retry once.
- **E03-REQ-03 — No other retry:** IF the first attempt fails with any other code, THEN the gateway shall return that code after one attempt.
- **E03-REQ-03 — Client abort:** IF the request token is cancelled, THEN the gateway shall stop without a retry or a `ClearPool` call.
- **E03-REQ-03 — Client abort log:** WHEN the request token is cancelled, the gateway shall log `Outcome = request-cancelled`.
- **E03-REQ-03 — Dispose:** The gateway shall dispose every connection it opens, on success and on every failure path.
- **E03-REQ-03 — Test only (INV-18):** The connect endpoint shall not read or write the system store, start an analyze run or touch the read cache.
- **E03-REQ-03 — No secrets (INV-19):** The gateway shall keep the raw and canonical connection strings out of every response, header and log.
- **E03-REQ-03 — Log record:** The gateway shall write one `gateway.connect` record per request holding only `Dialect`, `Outcome`, `Attempts` and `DurationMs`.
- **E03-REQ-05 — Dialect order:** The Connect sheet shall list PostgreSQL first and Firebird second (Decision Z3), each with an example connection string.
- **E03-REQ-05 — Not shipped:** WHILE a listed dialect's pack has no `Connect` part, the Connect sheet shall show the slice that brings it and block submit for it.
- **E03-REQ-05 — Roadmap dialects:** The Connect sheet shall not list SAP SQL Anywhere, MySQL, MariaDB, SQL Server or Oracle (Decisions Z3 and O1).
- **E03-REQ-04 — Test step:** WHEN the developer presses **Connect**, the console shall run the connect call as step 1 of the stepper.
- **E03-REQ-04 — Step state:** The console shall show each step state as icon plus text (`Pending`, `Running`, `Done`, `Failed`) with its elapsed time.
- **E03-REQ-04 — Test done:** WHEN the connect call returns 200, the console shall show step 1 ✅ `Done` with the server version.
- **E03-REQ-04 — Test failed:** IF the connect call returns a problem, THEN the console shall stop at step 1 and show its code and safe message.
- **E03-REQ-04 — Retry test:** WHEN step 1 has failed, the console shall offer **Retry test** and **Edit**.
- **E03-REQ-04 — Design (INV-24):** The Connect sheet shall use only `@beehexa/shadcn-vue` components and pass the steiger and design-system checks.

## Invariants & Boundaries

- Binding invariants: `INV-7` (time and size bounds: 10 s connect), `INV-18` (one operation per endpoint), `INV-19` (no secret exposure), `INV-24` (console design)
- Must not change: the pack contract of story 19.1 (call it, do not fork it). No change under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: each dialect's builder, allowlist, version query, capabilities and driver error numbers (story 19.4 for PostgreSQL, story 25.1 for Firebird, Decision P1); save (story 19.5); retest of a stored connection (story 19.6); the analyze step (story 20.1).

## Verification

API cases run through the gateway test host with a connect-only test pack (a unit seam), the story 19.2 scripted ADO.NET doubles, a fake clock and a log sink; no database is involved. The console rows run on the PostgreSQL pack over the mocked Npgsql driver and pass through story 19.4. "No secret" means neither `s3cret` nor the canonical string appears.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC1-1 (E03-REQ-03) | Fake pack opens; `DetectAsync` returns `1.2.3` with fake capabilities; clock advances 182 ms; POST `{dialect:"fake", connectionString:"Host=h;Password=s3cret"}` | 200; `ok=true`, `dialect="fake"`, `serverVersion="1.2.3"`, capabilities equal the fake ones, `redactedConnectionString="Host=h;Password=***"`, `durationMs=182` | API test |
| AC1-2 (E03-REQ-03) | Fake capabilities `FetchFirst`, `OrExpanded`, `MaxParameters=1499`; AC1-1 request | `limitStyle="fetch-first"`, `seekStyle="or-expanded"`, `maxParameters=1499`; camelCase names; body equals the `connect/ok` golden | API test + golden |
| AC1-3 (E03-REQ-03) | POST `{}`; POST `{dialect:"fake", connectionString:"  "}` | 400 `validation-failed` naming `dialect` and `connectionString`, then `connectionString` only; `Parse` not called | API test |
| AC1-4 (E03-REQ-03) | Registry holds only the test pack; POST with `dialect="sqlanywhere"`, then `"oracle"`, then `"db2"` | 400 `dialect-not-supported` each; zero connections created | API test |
| AC1-5 (E03-REQ-03) | `Parse` throws `connection-string-invalid`; then `connection-string-key-not-allowed` with `keys=["Foo"]` for `Foo=bar;Password=s3cret` | 400 `connection-string-invalid`; 400 `connection-string-key-not-allowed` with `keys=["Foo"]`, no `bar`, no secret | API test |
| AC1-6 (E03-REQ-03) | Open throws a fake driver error mapped to `connect-auth-failed` (`providerErrorNumber=18456`); two more runs map to `connect-database-not-found` and `connect-driver-error` | 422 with that code, `providerErrorNumber`, safe `detail`, `traceId`; one open and zero `ClearPool` per request | API test (scripted ADO.NET doubles) |
| AC1-7 (E03-REQ-03) | First open fails `connect-network-unreachable`; second succeeds | 200 as AC1-1; `ClearPool` once with the first connection; two opens; both disposed | API test |
| AC1-8 (E03-REQ-03) | Both opens fail `connect-tls-failed` | 422 `connect-tls-failed` from attempt 2; `ClearPool` once; two opens | API test |
| AC1-9 (INV-7) | Both opens block until cancelled; fake clock advances 10 s, then 10 s | 422 `connect-timeout`; `ClearPool` once; two opens; no real-time wait | API test (fake clock) |
| AC1-10 (E03-REQ-03) | `DetectAsync` throws `server-version-unsupported`; then `server-dialect-mismatch`; then the factory throws `driver-not-installed` | 422 with that code unchanged; one attempt each; no `ClearPool` | API test |
| AC1-11 (INV-18) | Store and analyze-queue spies; then the store throws on every access | Zero store reads or writes, analyze enqueues and read-cache calls; the request with the store down is also 200 | API test with spies |
| AC1-12 (INV-19) | Every request of AC1-1 … AC1-11 | No secret in bodies, headers or logs; one `gateway.connect` record per request with only the four fields | Response + log assertion |
| AC1-13 (E03-REQ-03) | Every request of AC1-1 … AC1-10 | Every created connection disposed | API test |
| AC1-15 (E03-REQ-03) | `Complete` returns `Host=h;Password=s3cret;Mode=done`; AC1-1, then AC1-6 and AC1-10 requests | 200 with `redactedConnectionString="Host=h;Password=***;Mode=done"`; `Complete` once, after detect, same connection; zero `Complete` calls on both failures | API test |
| AC1-16 (E03-REQ-03) | First open throws `OperationCanceledException` with the request alive, second succeeds; then both throw it; then `InvalidOperationException` with the default mapper | 200 with one `ClearPool`; 422 `connect-timeout` from attempt 2 with one `ClearPool`; 422 `connect-driver-error` after one attempt | API test (scripted opens) |
| AC1-17 (E03-REQ-03) | Open blocks; the client cancels before 10 s | No retry, zero `ClearPool`, one open, connection disposed; log `Outcome=request-cancelled`, no `connect-timeout` | API test |
| UI1-1 (E03-REQ-04) | Connect a PostgreSQL string; the mocked Npgsql driver answers `19.0` | Step 1 shows 🔄 `Running` with elapsed time, then ✅ `Done` with version 19.0 | Console (Playwright), accepted through story 19.4 |
| UI1-2 (E03-REQ-04, INV-18) | Wrong PostgreSQL password (`28P01` → `connect-auth-failed`) | Step 1 ❌ `Failed` with the code and safe message; **Retry test** and **Edit** shown; later steps stay `Pending`; the Connections list gains no row | Console (Playwright), accepted through story 19.4 |
| UI1-3 (E03-REQ-05) | Open the dialect picker | PostgreSQL first and selectable; Firebird second with `Arrives in U9` and submit blocked; no SAP SQL Anywhere, MySQL, MariaDB, SQL Server or Oracle entry | Console (Playwright), accepted through story 19.4 |
| UI1-4 (INV-24) | Connect sheet build | Only `@beehexa/shadcn-vue` components; steiger and the design-system check pass | CI lint |

Verify: Run the connect API tests with no database: a parsable string returns 200 with version and capabilities, a roadmap or unknown dialect returns 400 `dialect-not-supported`, a network failure retries once after `ClearPool`, and no secret appears in any body or log. Accepted in the console through story 19.4 (Developers test a PostgreSQL connection string from the Connect sheet): pick PostgreSQL, press **Connect** against the mocked Npgsql driver and see step 1 ✅ `Done` with version 19.0; a wrong password shows ❌ `connect-auth-failed` with **Retry test**, and the Connections list stays unchanged.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#connect-endpoint-contract), sections Connect endpoint contract, Categorized connect failures, Pooling
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connect-flow-client-side-orchestration), sections Connections and Connect flow
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry)
- story — [story 19.4](story-developers-test-a-postgresql-connection-string-from-the-connect-sheet.md) (PostgreSQL pack and console acceptance); [story 25.1 Connect to Firebird](../../epic-gw-u9-firebird-end-to-end/tickets/story-connect-firebird.md), case CF-13 (this endpoint with the Firebird pack)

## Notes

- Decision: 2026-12-14 (Decisions N3 and P1). Re-sliced into a vertical journey: the neutral connect endpoint plus the Connect sheet, the dialect picker and step 1 of the stepper (formerly in old E04 story 5). The Firebird acceptance is [story 25.1](../../epic-gw-u9-firebird-end-to-end/tickets/story-connect-firebird.md) case CF-13, so the former AC1-14 stays dropped.
- Decision: 2026-12-14 (Decision Z3). The dialect picker lists the release-1 dialects only: PostgreSQL from U3 and Firebird from U9 (`Arrives in U9` until then); the roadmap dialects and Oracle are not listed ([08 Connections](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections)).
- Decision: 2026-12-14 (Decision Z4). Built in U3; its API tests move it to review, and it is done when the console check of story 19.4 passes. The fake pack stays a unit-test seam; the console rows run on the PostgreSQL pack over the mocked Npgsql driver, not on the fake pack.
- Decision: 2026-12-14 (source: [01 pooling](../../../../arch-data-gateway/detail-design/01-connections.md#pooling)). The retry applies only to `connect-network-unreachable`, `connect-timeout` and `connect-tls-failed`; a retry cannot fix authentication or missing-database failures.
- Decision: 2026-12-14 (source: [01 connect endpoint contract](../../../../arch-data-gateway/detail-design/01-connections.md#connect-endpoint-contract)). `DetectAsync` gets the 30 s command budget and its expiry answers `connect-timeout`; a client abort is logged as `request-cancelled`, not as a registry code, because no response reaches the client.
- Decision: 2026-12-14. The C# contract, response table and sequence diagram moved to [01 connect endpoint contract](../../../../arch-data-gateway/detail-design/01-connections.md#connect-endpoint-contract); test-file paths were dropped.
- Assumption: the console checks run the gateway test host with the PostgreSQL pack over the mocked Npgsql driver; the Firebird journey is checked in U9 (story 25.1).
- Risk: medium — a wrong failure category sends the developer to the wrong fix, but nothing is saved or changed.
