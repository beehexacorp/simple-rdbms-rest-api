---
id: 6
type: story
title: "Developers view, edit, retest and delete a connection"
parent: epic-gw-u3-connect-to-postgresql
covers: ["E03-REQ-11", "E03-REQ-12", "E03-REQ-10"]
okrs: []
invariants: ["INV-17", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md"]
after: [5]
refined: true
hitl: false
risk: high
---

# Developers view, edit, retest and delete a connection

## Description

A developer opens a saved connection, sees its conditions and its policy read-only, edits it, retests it and deletes it from the Connections page. Retest is the only call that turns a row ✅ `Connected` with the server version or ❌ `Failed` with the reason; health stays advisory. The story is accepted on PostgreSQL with the mocked Npgsql driver.

## Requirements

- **E03-REQ-11 — Read:** WHEN `GET /api/v1/connections/{id}` names a saved connection, the gateway shall return it redacted with `health`, `conditions[]`, `lastConnectedAt` and an `ETag`.
- **E03-REQ-11 — Not found:** IF the id names no connection, THEN the gateway shall return 404 `connection-not-found`.
- **E03-REQ-11 — Replace:** WHEN `PUT /api/v1/connections/{id}` carries a matching `If-Match`, the gateway shall replace the connection and return 200 with a new `ETag`.
- **E03-REQ-11 — Complete on replace (Decision Y9):** WHEN a PUT carries a new connection string, the gateway shall detect and complete it as `POST` does and store the completed string.
- **E03-REQ-11 — Replace open failure:** IF that open or detection fails, THEN the gateway shall return the categorized 422 code of `/connect` and leave the stored connection unchanged.
- **E03-REQ-11 — Retest stores nothing:** WHEN a retest finishes, the gateway shall leave the stored connection string unchanged.
- **E03-REQ-11 — New data key:** WHEN a PUT carries a new connection string, the gateway shall encrypt it under a new data key.
- **E03-REQ-11 — Reset reachability:** WHEN a PUT carries a new connection string, the gateway shall write `Reachable` as `unknown` with reason `never-tested`.
- **E03-REQ-11 — Keep password:** WHEN a PUT omits the password, the gateway shall keep the stored password.
- **E03-REQ-11 — Missing If-Match:** IF a PUT has no `If-Match`, THEN the gateway shall return 428 `if-match-required`.
- **E03-REQ-11 — Stale If-Match:** IF a PUT carries a stale `If-Match`, THEN the gateway shall return 412 `precondition-failed`.
- **E03-REQ-11 — Pool on replace:** WHEN a PUT commits, the gateway shall clear the driver pool of the old canonical string.
- **E03-REQ-11 — Cache on replace:** WHEN a PUT commits, the gateway shall invalidate the connection's read-cache entry before it answers.
- **E03-REQ-11 — Delete:** WHEN `DELETE /api/v1/connections/{id}` names a connection, the gateway shall delete it with its data key and conditions and return 204.
- **E03-REQ-11 — Pool on delete:** WHEN a delete commits, the gateway shall clear the driver pool of the connection string.
- **E03-REQ-11 — Cache on delete:** WHEN a delete commits, the gateway shall invalidate the connection's read-cache entry before it answers.
- **E03-REQ-11 — Retest:** WHEN `POST /api/v1/connections/{id}/test` is called, the gateway shall decrypt the string in-process and connect with the E03-REQ-03 rules.
- **E03-REQ-11 — Retest success:** WHEN the retest succeeds, the gateway shall write `Reachable` as `true`.
- **E03-REQ-11 — Last connected:** WHEN the retest succeeds, the gateway shall set `lastConnectedAt` to the finish time.
- **E03-REQ-11 — Server facts:** WHEN the retest succeeds, the gateway shall store the detected `server_version` and capabilities.
- **E03-REQ-11 — Retest failure:** IF the retest fails with a connect code, THEN the gateway shall write `Reachable` as `false` with that code.
- **E03-REQ-11 — Retest failure answer:** IF the retest fails with a connect code, THEN the gateway shall return 422 with that code.
- **E03-REQ-11 — Ordered writes:** The gateway shall write a condition only when its `last_checked_at` is null or older than the check's start time.
- **E03-REQ-11 — Health:** WHEN a condition is written, the gateway shall recompute `health` from the conditions in the same transaction.
- **E03-REQ-11 — Advisory health (INV-17):** The gateway shall run retest, replace and delete on a connection whatever its `health`.
- **E03-REQ-11 — No secrets (INV-19):** The gateway shall keep the password out of every read, retest answer and log.
- **E03-REQ-10 — Search text on replace:** WHEN a PUT commits, the gateway shall rewrite the connection's search text in the same transaction.
- **E03-REQ-10 — Search text on delete:** WHEN a delete commits, the gateway shall remove the connection's search text in the same transaction.
- **E03-REQ-12 — Detail sheet:** WHEN the developer opens a connection, the console shall show its redacted string, status badge, both conditions with message and timestamps, and `lastConnectedAt`.
- **E03-REQ-12 — Policy shown:** WHEN the developer opens a connection, the console shall show its four policy values read-only (Decision Y8).
- **E03-REQ-12 — Retest action:** WHEN the developer presses **Retest**, the console shall call the retest endpoint and refresh the row.
- **E03-REQ-12 — Connected badge:** WHILE `Reachable` is `true`, the list shall show ✅ `Connected` with the server version.
- **E03-REQ-12 — Failed badge:** WHILE `Reachable` is `false`, the list shall show ❌ `Failed: <reason>`.
- **E03-REQ-12 — Edit:** WHEN the developer saves an edit, the stepper shall run the connect call and then `PUT` with the row's `ETag`.
- **E03-REQ-12 — Edit failed:** IF the `PUT` returns a problem, THEN the console shall stop at the save step and show its code.
- **E03-REQ-12 — Delete action:** WHEN the developer deletes a connection, the console shall call `DELETE` and remove the row.
- **E03-REQ-12 — No health gating (INV-17):** The console shall keep Retest, Edit and Delete enabled whatever the row's health.
- **E03-REQ-12 — Design (INV-24):** The detail sheet and row actions shall use only `@beehexa/shadcn-vue` components and pass the steiger and design-system checks.

## Invariants & Boundaries

- Binding invariants: `INV-17` (advisory health), `INV-19` (no secret exposure), `INV-24` (console design)
- Must not change: the connect rules of story 19.3 (reuse them for retest); the read-through cache kernel of story 18.4 (call its invalidation, do not change it). No change under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: the delete cascade to snapshots, annotations and analyze runs and the cancel of an active run (U4, story 20.1); the full connection monitor (problem column, condition badges, recommended actions; story 24.3); credential re-entry for flagged rows (story 19.9); the policy PATCH (story 19.7); the connection environment (roadmap with MCP, Decision Z2).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E03-REQ-11, INV-19 | GET a saved connection by id; GET an unknown id | 200 with `ETag`, `health`, `conditions[]`, no password; 404 `connection-not-found` | API test |
| E03-REQ-11 | PUT a new connection string whose open fails `connect-auth-failed`; retest a saved connection and compare the stored ciphertext before and after | 422 `connect-auth-failed`, row, `ETag` and data key unchanged; the retest leaves the stored ciphertext unchanged | API test (driver spy) |
| E03-REQ-11 | PUT a new connection string with a matching `If-Match` | 200 with a new `ETag`; one driver open; the decrypted stored string equals the completed string; new `rdbms_conn_keys` row; `Reachable` `unknown/never-tested`; `ClearPool` called once for the old string; read-cache entry gone before the answer | API test (driver spy, cache spy) |
| E03-REQ-11 | PUT without a password field | Stored password kept; a retest still connects | API test |
| E03-REQ-11 | PUT without `If-Match`; PUT with a stale `If-Match` | 428 `if-match-required`; 412 `precondition-failed`; row unchanged | API test |
| E03-REQ-11 | DELETE, then GET | 204, then 404; data key and conditions removed; `ClearPool` called once; read-cache entry gone before the 204 | API test (driver spy, cache spy) |
| E03-REQ-11 | Retest a PostgreSQL connection; the mocked Npgsql driver answers `19.0` | 200; `Reachable` `true`; `lastConnectedAt` set; `server_version` `19.0` and the PostgreSQL capabilities stored; health `healthy` | API test (mocked driver) |
| E03-REQ-11 | Retest where the open fails `connect-auth-failed` | 422 `connect-auth-failed`; `Reachable` `false/connect-auth-failed`; health `failing` | API test |
| E03-REQ-11 | A slow retest finishes after a newer retest (fake clock) | Older result ignored; health matches the newer conditions | Integration test |
| INV-17 | Connection with health `failing`: retest, PUT, DELETE | Each runs and returns its own result; none refused for health | API test |
| E03-REQ-10 | Rename 'ERP' to 'Kho hàng'; delete it | Search text holds `kho hang` after the PUT; no search text after the delete | Integration test |
| E03-REQ-12 | Saved PostgreSQL row ⚪ `Not tested`, press **Retest** (mocked Npgsql driver answering `19.0`) | Row shows ✅ `Connected` with version 19.0 and "Last connected" | Console (Playwright) |
| E03-REQ-12 | Retest with a wrong password (`28P01`) | Row shows ❌ `Failed: connect-auth-failed`; Edit and Retest stay enabled | Console (Playwright) |
| E03-REQ-12 Detail sheet, Policy shown | Open the detail of a retested PostgreSQL connection | Redacted string with `Password=***`; `CredentialsReadable` ✅ and `Reachable` ✅ with message and timestamps; "Last connected"; the policy reads `maxPageSize` 50, `timeoutSeconds` 30, writes off, count off, with no edit control | Console (Playwright) |
| E03-REQ-12 | Open the detail sheet, edit the name, save | Stepper runs connect, then `PUT` with `If-Match`; the list shows the new name | Console (Playwright) |
| E03-REQ-12 | Delete a row | Row removed; a reload no longer lists it | Console (Playwright) |
| INV-24 | Detail sheet and row actions build | Only `@beehexa/shadcn-vue` components; steiger and the design-system check pass | CI lint |

Verify: In the console, retest a ⚪ `Not tested` PostgreSQL connection against the mocked Npgsql driver and see ✅ `Connected` with version 19.0, open its detail and see both conditions and the read-only policy, edit its name, then delete it; a PUT without `If-Match` returns 428.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#connection-health-conditions-decision-2026-12-12), sections Connection health conditions, API contract, Pooling
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l), read-cache invalidation
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections), sections Connections and Connect flow
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1), Connection Management rows
- story — [story 18.4, read-through cache](../../epic-gw-u2-system-store-and-settings/tickets/story-read-and-change-runtime-settings.md); [story 19.7, policy PATCH](story-developers-see-a-connections-policy-and-change-it-through-the-api.md)

## Notes

- Decision: 2026-12-14 (Decision N3). Re-sliced into a vertical journey: get, replace, retest and delete with their conditions (former story 2) plus the detail sheet, edit, Retest and Delete in the console (former story 5). The full monitor is story 24.3 in U8.
- Decision: 2026-12-14 (source: [01 health conditions](../../../../arch-data-gateway/detail-design/01-connections.md#connection-health-conditions-decision-2026-12-12) and [01 pooling](../../../../arch-data-gateway/detail-design/01-connections.md#pooling)). Retest is the writer that turns a row ✅ `Connected`; it stores `server_version` and capabilities. Replace and delete clear the pool and invalidate the read-cache entry owned by story 18.4 before they answer.
- Decision: 2026-12-14 (Decision Z4). Retest is accepted on PostgreSQL with the mocked Npgsql driver (story 19.4 pack), not on the fake pack; the Firebird retest is checked in U9, so this story does not wait on story 25.1.
- Decision: 2026-12-14 (handoff with story 18.4). This story registers the Connection read-through cache entry in the story 18.4 kernel (filled on first data-plane use, per [00 Data-plane read cache](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l)); story 19.7 invalidates the same entry on policy changes. The entry holds no environment (Decision Z2).
- Decision: 2026-12-14 (Decision Y8; [08 pages](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#pages)). The connection detail shows the conditions panel and the policy values read-only; the policy is changed only through the API (story 19.7).
- Risk: high — a stale pool or cache entry after replace or delete would send data-plane queries to the old database.
- Decision: 2026-12-14 (Decision Y9, user; [01 API contract](../../../../arch-data-gateway/detail-design/01-connections.md#api-contract)). A PUT with a new connection string completes and stores it like `POST` (story 19.5); a failed open or detect returns the categorized 422 code and changes nothing; Retest never re-stores the string. A PUT that only renames or omits the password does not open the target.
- Extra check: after a PUT that changes the host, retest the connection and confirm the driver spy opens the new canonical string and the read cache refills with the new host.
