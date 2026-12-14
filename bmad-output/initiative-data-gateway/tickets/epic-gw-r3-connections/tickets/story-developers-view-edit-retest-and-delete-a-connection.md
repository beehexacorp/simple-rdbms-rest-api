---
id: 5
type: story
title: "Developers view, edit, retest and delete a connection"
parent: "epic-gw-r3-connections"
covers: ["REQ-03", "REQ-12", "REQ-16"]
okrs: []
invariants: ["INV-17", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [2]
refined: true
hitl: false
risk: high
---

# Developers view, edit, retest and delete a connection

## Description

A developer opens a saved connection, edits it, retests it and deletes it from the Connections page. Retest is the only call that turns a row ✅ `Connected` with the server version or ❌ `Failed` with the reason; health stays advisory.

## Requirements

- **REQ-03 — Read:** WHEN `GET /api/v1/connections/{id}` names a saved connection, the gateway shall return it redacted with `health`, `conditions[]`, `lastConnectedAt` and an `ETag`.
- **REQ-03 — Not found:** IF the id names no connection, THEN the gateway shall return 404 `connection-not-found`.
- **REQ-03 — Replace:** WHEN `PUT /api/v1/connections/{id}` carries a matching `If-Match`, the gateway shall replace the connection and return 200 with a new `ETag`.
- **REQ-03 — Complete on replace (Decision Y9):** WHEN a PUT carries a new connection string, the gateway shall detect and complete it as `POST` does and store the completed string.
- **REQ-03 — Replace open failure:** IF that open or detection fails, THEN the gateway shall return the categorized 422 code of `/connect` and leave the stored connection unchanged.
- **REQ-03 — Retest stores nothing:** WHEN a retest finishes, the gateway shall leave the stored connection string unchanged.
- **REQ-03 — New data key:** WHEN a PUT carries a new connection string, the gateway shall encrypt it under a new data key.
- **REQ-03 — Reset reachability:** WHEN a PUT carries a new connection string, the gateway shall write `Reachable` as `unknown` with reason `never-tested`.
- **REQ-03 — Keep password:** WHEN a PUT omits the password, the gateway shall keep the stored password.
- **REQ-03 — Missing If-Match:** IF a PUT has no `If-Match`, THEN the gateway shall return 428 `if-match-required`.
- **REQ-03 — Stale If-Match:** IF a PUT carries a stale `If-Match`, THEN the gateway shall return 412 `precondition-failed`.
- **REQ-03 — Pool on replace:** WHEN a PUT commits, the gateway shall clear the driver pool of the old canonical string.
- **REQ-03 — Cache on replace:** WHEN a PUT commits, the gateway shall invalidate the connection's read-cache entry before it answers.
- **REQ-03 — Delete:** WHEN `DELETE /api/v1/connections/{id}` names a connection, the gateway shall delete it with its data key and conditions and return 204.
- **REQ-03 — Pool on delete:** WHEN a delete commits, the gateway shall clear the driver pool of the connection string.
- **REQ-03 — Cache on delete:** WHEN a delete commits, the gateway shall invalidate the connection's read-cache entry before it answers.
- **REQ-03 — Retest:** WHEN `POST /api/v1/connections/{id}/test` is called, the gateway shall decrypt the string in-process and connect with the REQ-01 rules.
- **REQ-03 — Retest success:** WHEN the retest succeeds, the gateway shall write `Reachable` as `true`.
- **REQ-03 — Last connected:** WHEN the retest succeeds, the gateway shall set `lastConnectedAt` to the finish time.
- **REQ-03 — Server facts:** WHEN the retest succeeds, the gateway shall store the detected `server_version` and capabilities.
- **REQ-03 — Retest failure:** IF the retest fails with a connect code, THEN the gateway shall write `Reachable` as `false` with that code.
- **REQ-03 — Retest failure answer:** IF the retest fails with a connect code, THEN the gateway shall return 422 with that code.
- **REQ-03 — Ordered writes:** The gateway shall write a condition only when its `last_checked_at` is null or older than the check's start time.
- **REQ-03 — Health:** WHEN a condition is written, the gateway shall recompute `health` from the conditions in the same transaction.
- **REQ-03 — Advisory health (INV-17):** The gateway shall run retest, replace and delete on a connection whatever its `health`.
- **REQ-03 — No secrets (INV-19):** The gateway shall keep the password out of every read, retest answer and log.
- **REQ-16 — Search text on replace:** WHEN a PUT commits, the gateway shall rewrite the connection's search text in the same transaction.
- **REQ-16 — Search text on delete:** WHEN a delete commits, the gateway shall remove the connection's search text in the same transaction.
- **REQ-12 — Detail sheet:** WHEN the developer opens a connection, the console shall show its redacted string, status badge, both conditions with message and timestamps, and `lastConnectedAt`.
- **REQ-12 — Retest action:** WHEN the developer presses **Retest**, the console shall call the retest endpoint and refresh the row.
- **REQ-12 — Connected badge:** WHILE `Reachable` is `true`, the list shall show ✅ `Connected` with the server version.
- **REQ-12 — Failed badge:** WHILE `Reachable` is `false`, the list shall show ❌ `Failed: <reason>`.
- **REQ-12 — Edit:** WHEN the developer saves an edit, the stepper shall run the connect call and then `PUT` with the row's `ETag`.
- **REQ-12 — Edit failed:** IF the `PUT` returns a problem, THEN the console shall stop at the save step and show its code.
- **REQ-12 — Delete action:** WHEN the developer deletes a connection, the console shall call `DELETE` and remove the row.
- **REQ-12 — No health gating (INV-17):** The console shall keep Retest, Edit and Delete enabled whatever the row's health.
- **REQ-12 — Design (INV-24):** The detail sheet and row actions shall use only `@beehexa/shadcn-vue` components and pass the steiger and design-system checks.

## Invariants & Boundaries

- Binding invariants: `INV-17` (advisory health), `INV-19` (no secret exposure), `INV-24` (console design)
- Must not change: the connect rules of story 1 (reuse them for retest); the read-through cache kernel of E02 story 4 (call its invalidation, do not change it). No change under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the E01 story 1 architecture test).
- Out of scope: the delete cascade to snapshots, annotations and analyze runs and the cancel of an active run (E05); the full connection monitor (problem column, condition badges, recommended actions; E05 story 8); credential re-entry for flagged rows (story 6).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-03, INV-19 | GET a saved connection by id; GET an unknown id | 200 with `ETag`, `health`, `conditions[]`, no password; 404 `connection-not-found` | API test |
| REQ-03 | PUT a new connection string whose open fails `connect-auth-failed`; retest a saved connection and compare the stored ciphertext before and after | 422 `connect-auth-failed`, row, `ETag` and data key unchanged; the retest leaves the stored ciphertext unchanged | API test (driver spy) |
| REQ-03 | PUT a new connection string with a matching `If-Match` | 200 with a new `ETag`; one driver open; the decrypted stored string equals the completed string; new `rdbms_conn_keys` row; `Reachable` `unknown/never-tested`; `ClearPool` called once for the old string; read-cache entry gone before the answer | API test (driver spy, cache spy) |
| REQ-03 | PUT without a password field | Stored password kept; a retest still connects | API test |
| REQ-03 | PUT without `If-Match`; PUT with a stale `If-Match` | 428 `if-match-required`; 412 `precondition-failed`; row unchanged | API test |
| REQ-03 | DELETE, then GET | 204, then 404; data key and conditions removed; `ClearPool` called once; read-cache entry gone before the 204 | API test (driver spy, cache spy) |
| REQ-03 | Retest on the fake pack, detect returns `1.2.3` | 200; `Reachable` `true`; `lastConnectedAt` set; `server_version` `1.2.3` and capabilities stored; health `healthy` | API test |
| REQ-03 | Retest where the open fails `connect-auth-failed` | 422 `connect-auth-failed`; `Reachable` `false/connect-auth-failed`; health `failing` | API test |
| REQ-03 | A slow retest finishes after a newer retest (fake clock) | Older result ignored; health matches the newer conditions | Integration test |
| INV-17 | Connection with health `failing`: retest, PUT, DELETE | Each runs and returns its own result; none refused for health | API test |
| REQ-16 | Rename 'ERP' to 'Kho hàng'; delete it | Search text holds `kho hang` after the PUT; no search text after the delete | Integration test |
| REQ-12 | Saved row ⚪ `Not tested`, press **Retest** | Row shows ✅ `Connected` with version `1.2.3` and "Last connected" | Playwright |
| REQ-12 | Retest with a wrong password | Row shows ❌ `Failed: connect-auth-failed`; Edit and Retest stay enabled | Playwright |
| REQ-12 | Open the detail sheet, edit the name, save | Stepper runs connect, then `PUT` with `If-Match`; the list shows the new name | Playwright |
| REQ-12 | Delete a row | Row removed; a reload no longer lists it | Playwright |
| INV-24 | Detail sheet and row actions build | Only `@beehexa/shadcn-vue` components; steiger and the design-system check pass | CI lint |

Verify: In the console, retest a ⚪ `Not tested` connection and see ✅ `Connected` with the version, edit its name, then delete it; a PUT without `If-Match` returns 428.

## References

- parent — [epic-gw-r3-connections](../epic-gw-r3-connections.md), section Requirements
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#connection-health-conditions-decision-2026-12-12), sections Connection health conditions, API contract, Pooling
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l), read-cache invalidation
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections), sections Connections and Connect flow
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1), Connection Management rows
- story — [E02 story 4, read-through cache](../../epic-gw-r2-system-store/tickets/story-manage-system-mode-and-settings.md)

## Notes

- Decision: 2026-12-14 (Decision N3). Re-sliced into a vertical journey: get, replace, retest and delete with their conditions (former story 2) plus the detail sheet, edit, Retest and Delete in the console (former story 5). The full monitor stays in E05 story 8.
- Decision: 2026-12-14 (source: [01 health conditions](../../../../arch-data-gateway/detail-design/01-connections.md#connection-health-conditions-decision-2026-12-12) and [01 pooling](../../../../arch-data-gateway/detail-design/01-connections.md#pooling)). Retest is the writer that turns a row ✅ `Connected`; it stores `server_version` and capabilities. Replace and delete clear the pool and invalidate the read-cache entry owned by E02 story 4 before they answer.
- Decision: 2026-12-14. Retest is verified on the fake dialect pack; the Firebird retest is an epic Done-when check, so this story does not wait on Connect to Firebird.
- Decision: 2026-12-14 (handoff with E02 story 4). This story registers the Connection read-through cache entry in the E02 story 4 kernel (filled on first data-plane use, per [00 Data-plane read cache](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l)); story 3 invalidates the same entry on environment and policy changes.
- Risk: high — a stale pool or cache entry after replace or delete would send data-plane queries to the old database.
- Decision: 2026-12-14 (Decision Y9, user; [01 API contract](../../../../arch-data-gateway/detail-design/01-connections.md#api-contract)). A PUT with a new connection string completes and stores it like `POST` (story 2); a failed open or detect returns the categorized 422 code and changes nothing; Retest never re-stores the string. A PUT that only renames or omits the password does not open the target.
- Extra check: after a PUT that changes the host, retest the connection and confirm the driver spy opens the new canonical string and the read cache refills with the new host.
