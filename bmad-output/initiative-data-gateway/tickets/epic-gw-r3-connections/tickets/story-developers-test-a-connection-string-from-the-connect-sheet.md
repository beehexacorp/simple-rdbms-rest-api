---
id: 1
type: story
title: "Developers test a connection string from the Connect sheet"
parent: "epic-gw-r3-connections"
covers: ["REQ-01", "REQ-07", "REQ-09"]
okrs: []
invariants: ["INV-7", "INV-18", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: ["1.2", "3.1", "3.7", "3.8"]
refined: true
hitl: false
risk: medium
---

# Developers test a connection string from the Connect sheet

## Description

A developer picks a dialect in the console Connect sheet, presses **Connect** and sees step 1 of the stepper end ✅ with the server version or ❌ with one categorized reason, while the gateway saves nothing. The story completes on the fake dialect pack; each dialect pack's Connect story enables its own dialect.

## Requirements

- **REQ-01 — Connect:** WHEN a parsable string is posted with a `dialect` whose pack has the `Connect` part, the gateway shall return 200 `ConnectResultDto` with version and capabilities.
- **REQ-01 — Request validation:** IF `dialect` or `connectionString` is missing or blank, THEN the gateway shall return 400 `validation-failed` naming each missing field.
- **REQ-01 — Unsupported dialect:** IF the registry cannot resolve the `Connect` part of the dialect, THEN the gateway shall return 400 `dialect-not-supported`.
- **REQ-01 — Parse:** IF the pack's `Parse` throws a `GatewayException`, THEN the gateway shall return 400 with that exception's code.
- **REQ-01 — Rejected keys:** WHEN the pack rejects keys, the gateway shall list only the rejected key names in the `keys` extension.
- **REQ-01 — Complete:** WHEN `DetectAsync` returns the server info, the gateway shall call the pack's `Complete` once on the same open connection.
- **REQ-01 — Completed preview:** The gateway shall return the redacted form of the completed string as `redactedConnectionString`.
- **REQ-01 — No Complete on failure:** IF the open or the detect fails, THEN the gateway shall skip the `Complete` call.
- **REQ-01 — Open budget (INV-7):** The gateway shall bound `OpenAsync` by a 10 s budget beside the pack's forced driver connect timeout.
- **REQ-01 — Detect budget:** The gateway shall bound `DetectAsync` by a 30 s budget.
- **REQ-01 — Budget expiry:** IF either budget expires, THEN the gateway shall answer `connect-timeout`.
- **REQ-01 — Driver connect timer:** IF `OpenAsync` throws `OperationCanceledException` while the request token is alive, THEN the gateway shall classify the failure as `connect-timeout`.
- **REQ-01 — Other open error:** IF `OpenAsync` throws any other non-database exception, THEN the gateway shall return the pack's `MapOther` code, else `connect-driver-error`.
- **REQ-01 — Categorized failure:** IF `OpenAsync` or `DetectAsync` throws a `DbException`, THEN the gateway shall return 422 with the one code from the pack's error mapper.
- **REQ-01 — Pack failure codes:** IF `DetectAsync` or the provider factory throws a `GatewayException`, THEN the gateway shall return 422 with that code unchanged.
- **REQ-01 — Retry once:** IF the first attempt fails with `connect-network-unreachable`, `connect-timeout` or `connect-tls-failed`, THEN the gateway shall clear the pool and retry once.
- **REQ-01 — No other retry:** IF the first attempt fails with any other code, THEN the gateway shall return that code after one attempt.
- **REQ-01 — Client abort:** IF the request token is cancelled, THEN the gateway shall stop without a retry or a `ClearPool` call.
- **REQ-01 — Client abort log:** WHEN the request token is cancelled, the gateway shall log `Outcome = request-cancelled`.
- **REQ-01 — Dispose:** The gateway shall dispose every connection it opens, on success and on every failure path.
- **REQ-01 — Test only (INV-18):** The connect endpoint shall not read or write the system store, start an analyze run or touch the read cache.
- **REQ-01 — No secrets (INV-19):** The gateway shall keep the raw and canonical connection strings out of every response, header and log.
- **REQ-01 — Log record:** The gateway shall write one `gateway.connect` record per request holding only `Dialect`, `Outcome`, `Attempts` and `DurationMs`.
- **REQ-09 — Dialect order:** The Connect sheet shall list the scheduled dialects in Decision O1 order, each with an example connection string.
- **REQ-09 — Not shipped:** WHILE a dialect's pack has no `Connect` part, the Connect sheet shall show `Arrives with its dialect pack` and block submit for it.
- **REQ-09 — Oracle:** WHILE Decision O1 ignores Oracle, the Connect sheet shall not list Oracle.
- **REQ-07 — Test step:** WHEN the developer presses **Connect**, the console shall run the connect call as step 1 of the stepper.
- **REQ-07 — Step state:** The console shall show each step state as icon plus text (`Pending`, `Running`, `Done`, `Failed`) with its elapsed time.
- **REQ-07 — Test done:** WHEN the connect call returns 200, the console shall show step 1 ✅ `Done` with the server version.
- **REQ-07 — Test failed:** IF the connect call returns a problem, THEN the console shall stop at step 1 and show its code and safe message.
- **REQ-07 — Retry test:** WHEN step 1 has failed, the console shall offer **Retry test** and **Edit**.
- **REQ-07 — Design (INV-24):** The Connect sheet shall use only `@beehexa/shadcn-vue` components and pass the steiger and design-system checks.

## Invariants & Boundaries

- Binding invariants: `INV-7` (time and size bounds: 10 s connect), `INV-18` (one operation per endpoint), `INV-19` (no secret exposure), `INV-24` (console design)
- Must not change: the pack contract of the core pipeline (call it, do not fork it). No change under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the E01 story 1 architecture test).
- Out of scope: each dialect's builder, allowlist, version query, capabilities and driver error numbers (the Connect story of each dialect pack, Decision P1); save (story 2); retest of a stored connection (story 5); the analyze step (E05).

## Verification

API cases run through the gateway test host with a connect-only test pack, a fake clock and a log sink; no database is involved. "No secret" means neither `s3cret` nor the canonical string appears.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC1-1 (REQ-01) | Fake pack opens; `DetectAsync` returns `1.2.3` with fake capabilities; clock advances 182 ms; POST `{dialect:"fake", connectionString:"Host=h;Password=s3cret"}` | 200; `ok=true`, `dialect="fake"`, `serverVersion="1.2.3"`, capabilities equal the fake ones, `redactedConnectionString="Host=h;Password=***"`, `durationMs=182` | API test |
| AC1-2 (REQ-01) | Fake capabilities `FetchFirst`, `OrExpanded`, `MaxParameters=1499`; AC1-1 request | `limitStyle="fetch-first"`, `seekStyle="or-expanded"`, `maxParameters=1499`; camelCase names; body equals the `connect/ok` golden | API test + golden |
| AC1-3 (REQ-01) | POST `{}`; POST `{dialect:"fake", connectionString:"  "}` | 400 `validation-failed` naming `dialect` and `connectionString`, then `connectionString` only; `Parse` not called | API test |
| AC1-4 (REQ-01) | Registry holds only the fake pack; POST with `dialect="db2"`, then `"oracle"` | 400 `dialect-not-supported` each; zero connections created | API test |
| AC1-5 (REQ-01) | `Parse` throws `connection-string-invalid`; then `connection-string-key-not-allowed` with `keys=["Foo"]` for `Foo=bar;Password=s3cret` | 400 `connection-string-invalid`; 400 `connection-string-key-not-allowed` with `keys=["Foo"]`, no `bar`, no secret | API test |
| AC1-6 (REQ-01) | Open throws a fake driver error mapped to `connect-auth-failed` (`providerErrorNumber=18456`); two more runs map to `connect-database-not-found` and `connect-driver-error` | 422 with that code, `providerErrorNumber`, safe `detail`, `traceId`; one open and zero `ClearPool` per request | API test (scripted ADO.NET doubles) |
| AC1-7 (REQ-01) | First open fails `connect-network-unreachable`; second succeeds | 200 as AC1-1; `ClearPool` once with the first connection; two opens; both disposed | API test |
| AC1-8 (REQ-01) | Both opens fail `connect-tls-failed` | 422 `connect-tls-failed` from attempt 2; `ClearPool` once; two opens | API test |
| AC1-9 (INV-7) | Both opens block until cancelled; fake clock advances 10 s, then 10 s | 422 `connect-timeout`; `ClearPool` once; two opens; no real-time wait | API test (fake clock) |
| AC1-10 (REQ-01) | `DetectAsync` throws `server-version-unsupported`; then `server-dialect-mismatch`; then the factory throws `driver-not-installed` | 422 with that code unchanged; one attempt each; no `ClearPool` | API test |
| AC1-11 (INV-18) | Store and analyze-queue spies; then the store throws on every access | Zero store reads or writes, analyze enqueues and read-cache calls; the request with the store down is also 200 | API test with spies |
| AC1-12 (INV-19) | Every request of AC1-1 … AC1-11 | No secret in bodies, headers or logs; one `gateway.connect` record per request with only the four fields | Response + log assertion |
| AC1-13 (REQ-01) | Every request of AC1-1 … AC1-10 | Every created connection disposed | API test |
| AC1-15 (REQ-01) | `Complete` returns `Host=h;Password=s3cret;Mode=done`; AC1-1, then AC1-6 and AC1-10 requests | 200 with `redactedConnectionString="Host=h;Password=***;Mode=done"`; `Complete` once, after detect, same connection; zero `Complete` calls on both failures | API test |
| AC1-16 (REQ-01) | First open throws `OperationCanceledException` with the request alive, second succeeds; then both throw it; then `InvalidOperationException` with the default mapper | 200 with one `ClearPool`; 422 `connect-timeout` from attempt 2 with one `ClearPool`; 422 `connect-driver-error` after one attempt | API test (scripted opens) |
| AC1-17 (REQ-01) | Open blocks; the client cancels before 10 s | No retry, zero `ClearPool`, one open, connection disposed; log `Outcome=request-cancelled`, no `connect-timeout` | API test |
| UI1-1 (REQ-07) | Connect a fake-pack string | Step 1 shows 🔄 `Running` with elapsed time, then ✅ `Done` with the version | Playwright |
| UI1-2 (REQ-07) | Wrong password (`connect-auth-failed`) | Step 1 ❌ `Failed` with the code and safe message; **Retry test** and **Edit** shown; later steps stay `Pending` | Playwright |
| UI1-3 (REQ-09) | Open the dialect picker | Six scheduled dialects in O1 order, no Oracle; dialects without a shipped Connect part show `Arrives with its dialect pack` and cannot be submitted | Playwright |
| UI1-4 (INV-24) | Connect sheet build | Only `@beehexa/shadcn-vue` components; steiger and the design-system check pass | CI lint |

Verify: In the console, connect a fake-pack connection string and see step 1 ✅ with the version; a wrong password shows ❌ `connect-auth-failed` with **Retry test**, and nothing is saved.

## References

- parent — [epic-gw-r3-connections](../epic-gw-r3-connections.md), section Requirements
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#connect-endpoint-contract), sections Connect endpoint contract, Categorized connect failures, Pooling
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connect-flow-client-side-orchestration), sections Connections and Connect flow
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry)
- story — [Connect to Firebird](../../epic-gw-dialect-firebird/tickets/story-connect-firebird.md), case CF-13 (this endpoint with the Firebird pack)

## Notes

- Decision: 2026-12-14 (Decisions N3, O1, P1). Re-sliced into a vertical journey: the neutral connect endpoint plus the Connect sheet, the dialect picker and step 1 of the stepper (formerly in story 5). The story completes on the fake dialect pack (core story 8); the Firebird acceptance is [Connect to Firebird](../../epic-gw-dialect-firebird/tickets/story-connect-firebird.md) case CF-13, so the former AC1-14 is dropped and the wait cycle with Connect to Firebird is gone.
- Decision: 2026-12-14 (source: [01 pooling](../../../../arch-data-gateway/detail-design/01-connections.md#pooling)). The retry applies only to `connect-network-unreachable`, `connect-timeout` and `connect-tls-failed`; a retry cannot fix authentication or missing-database failures.
- Decision: 2026-12-14 (source: [01 connect endpoint contract](../../../../arch-data-gateway/detail-design/01-connections.md#connect-endpoint-contract)). `DetectAsync` gets the 30 s command budget and its expiry answers `connect-timeout`; a client abort is logged as `request-cancelled`, not as a registry code, because no response reaches the client.
- Decision: 2026-12-14. The C# contract, response table and sequence diagram moved to [01 connect endpoint contract](../../../../arch-data-gateway/detail-design/01-connections.md#connect-endpoint-contract); test-file paths were dropped.
- Assumption: the console checks stub the BFF answers and mark the fake dialect as shipped in the test build; the real Firebird journey is an epic Done-when check.
- Risk: medium — a wrong failure category sends the developer to the wrong fix, but nothing is saved or changed.
