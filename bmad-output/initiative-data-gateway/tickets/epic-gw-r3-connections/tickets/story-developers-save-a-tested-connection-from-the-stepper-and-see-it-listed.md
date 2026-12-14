---
id: 2
type: story
title: "Developers save a tested connection from the stepper and see it listed"
parent: "epic-gw-r3-connections"
covers: ["REQ-02", "REQ-10", "REQ-11", "REQ-16"]
okrs: []
invariants: ["INV-18", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md"]
after: [1, "2.2", "2.4"]
refined: true
hitl: false
risk: high
---

# Developers save a tested connection from the stepper and see it listed

## Description

After a successful test, the stepper saves the connection: the gateway opens the target once to detect the server and complete the connection string, then stores the completed string encrypted under the machine key ring (Decision Y9). The new row appears in the Connections list as ⚪ `Not tested` with the detected version. Saving starts no analyze run, and the list shows no secret.

## Requirements

- **REQ-02 — Save only:** WHEN `POST /api/v1/connections` carries a valid body, the gateway shall store the connection and return 201 with `Location` and a redacted body.
- **REQ-02 — Detect and complete (Decision Y9):** WHEN `POST /api/v1/connections` carries a valid body, the gateway shall open the target once and run `DetectAsync` and `IConnectionProvider.Complete`.
- **REQ-02 — Store completed string:** WHEN detection succeeds, the gateway shall store the completed connection string with `server_version` and `capabilities`.
- **REQ-02 — Save open failure:** IF the open or the detection fails, THEN the gateway shall return the same categorized 422 code as `/connect` and store nothing.
- **REQ-02 — No analyze (INV-18):** WHEN a connection is created, the gateway shall not start an analyze run.
- **REQ-02 — Not tested:** WHEN a connection is created, the gateway shall write the `Reachable` condition as `unknown` with reason `never-tested`.
- **REQ-02 — Credentials readable:** WHEN a connection is created, the gateway shall write the `CredentialsReadable` condition as `true`.
- **REQ-02 — Health unknown:** WHEN a connection is created, the gateway shall set its advisory health to `unknown`.
- **REQ-02 — Parse:** IF the connection string fails the pack's parse or allowlist, THEN the gateway shall return 400 with the pack's code.
- **REQ-02 — Name taken:** IF the name already exists, THEN the gateway shall return 409 `connection-name-taken`.
- **REQ-02 — Envelope:** The gateway shall encrypt each connection string with AES-GCM under a random per-connection 256-bit data key.
- **REQ-02 — Row binding:** The gateway shall use the connection id as the AES-GCM associated data.
- **REQ-02 — Wrapped key:** The gateway shall wrap each data key with the machine key ring under purpose `rdbms.conn-dek.v1`.
- **REQ-02 — No secrets (INV-19):** The gateway shall return only the redacted connection string in every connection response.
- **REQ-16 — Search text on create:** WHEN a connection is created, the gateway shall write its normalized search text in the same transaction.
- **REQ-11 — First page:** WHEN `GET /api/v1/connections` has no query parameters, the gateway shall return the first 50 connections ordered by `name:asc`.
- **REQ-10 — Save step:** WHEN step 1 is `Done`, the console shall run the save call as step 2 of the stepper.
- **REQ-10 — Save failed:** IF the save call returns a problem, THEN the console shall stop at step 2 and show its code and safe message.
- **REQ-10 — Retry save:** WHEN the developer presses **Retry save**, the console shall re-run step 2 without a new connect call.
- **REQ-11 — List row:** The Connections list shall show the name, dialect, redacted host and database, version, status badge and "Last connected" of each connection.
- **REQ-11 — Not tested badge:** WHILE `Reachable` is `unknown`, the list shall show ⚪ `Not tested` for that row.
- **REQ-11 — New row:** WHEN step 2 is `Done`, the console shall show the saved connection in the list.
- **REQ-11 — Design (INV-24):** The list and step 2 shall use only `@beehexa/shadcn-vue` components and pass the steiger and design-system checks.

## Invariants & Boundaries

- Binding invariants: `INV-18` (one operation per endpoint), `INV-19` (no secret exposure), `INV-24` (console design)
- Must not change: the key ring and canary of E02 story 2 (use them, do not change them). No change under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the E01 story 1 architecture test).
- Out of scope: get, replace, retest and delete (story 5); environment and policy (story 3); search, filter and Load more (story 4); the `Analyzed` condition (E05).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-02 | Create a fake-pack connection | 201 with `Location`; store row ciphertext ≠ plaintext; `rdbms_conn_keys` row present | Integration test (SQLite store) |
| REQ-02, INV-18 | Create a fake-pack connection whose scripted `Complete` adds a forced setting | 201; exactly one driver open; the decrypted stored string equals the completed string (with the forced setting); `server_version` stored; health `unknown`; `Reachable` `unknown/never-tested`; `CredentialsReadable` `true`; no analyze run | API test (driver spy) |
| REQ-02 | Create where the scripted open fails `connect-network-unreachable` | 422 `connect-network-unreachable`; no connection row and no `rdbms_conn_keys` row | API test (driver spy) |
| REQ-02 | Create with an unknown key; create with a duplicate name | 400 `connection-string-key-not-allowed`; 409 `connection-name-taken`; no new row | API test |
| INV-19 | Store dump read on a host with another machine-id; every 201 body | Ciphertext cannot be decrypted; no body holds the password | Integration test |
| REQ-16 | Create 'Kho hàng' | Search text row holds `kho hang` in the same transaction | Integration test |
| REQ-11 | 3 saved connections; `GET /api/v1/connections` | `items` in `name:asc` order; no password; `pageInfo` present | API test |
| REQ-10, REQ-11 | Connect a fake-pack connection through steps 1–2 | Both steps ✅ `Done` with elapsed times; the new row shows ⚪ `Not tested` with the detected version | Playwright |
| REQ-10 | Save fails `connection-name-taken`, rename, **Retry save** | Step 2 ❌ with the code, then ✅; exactly one `POST /connect` in the network log | Playwright |
| INV-24 | Connections list and step 2 build | Only `@beehexa/shadcn-vue` components; steiger and the design-system check pass | CI lint |

Verify: In the console, connect and save a fake-pack connection through the stepper; the list shows it as ⚪ `Not tested` with the detected version, the stored row holds only ciphertext of the completed string, and a save whose open fails stores nothing.

## References

- parent — [epic-gw-r3-connections](../epic-gw-r3-connections.md), section Requirements
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#encryption-machine-bound-envelope), sections Encryption, Connection health conditions, API contract
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections), sections Connections and Connect flow
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity)
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12), migration `R3_Connections`
- story — [E02 story 2, key ring](../../epic-gw-r2-system-store/tickets/story-protect-secrets-with-key-ring.md); [E02 story 4, list kernel](../../epic-gw-r2-system-store/tickets/story-manage-system-mode-and-settings.md)

## Notes

- Decision: 2026-12-14 (Decision N3). Re-sliced into a vertical journey: create and the connection conditions written at create (former story 2), step 2 of the stepper and the Connections list without search (former story 5). Get, replace, retest and delete moved to story 5.
- Decision: 2026-12-14 (source: [01 health conditions](../../../../arch-data-gateway/detail-design/01-connections.md#connection-health-conditions-decision-2026-12-12)). Nothing writes `Connected` at save: after test → save the row shows ⚪ `Not tested` with the version detected at save (Decision Y9), and Retest (story 5) turns it ✅ `Connected`. Create writes `Reachable` `never-tested` only; the `Analyzed` condition and its `never-analyzed` reason arrive with E05.
- Decision: 2026-12-14 (Decision Y9, user; closes epic open question S2; [01 API contract](../../../../arch-data-gateway/detail-design/01-connections.md#api-contract)). Save stores the completed connection string: `POST` opens the target once, runs `DetectAsync` and `IConnectionProvider.Complete`, and stores the completed string with the detected version; a failed open or detect returns the categorized 422 code and stores nothing. `/connect` (story 1) only displays the redacted form, and Retest (story 5) does not re-store the string. The open is part of the save operation, not a chained call, so INV-18 holds: the console still orchestrates test → save → analyze.
- Decision: 2026-12-14. Connection rows need the key ring of E02 story 2 and the list kernel of E02 story 4 (`after` "2.2", "2.4"); a new connection has no read-cache entry, so create invalidates nothing.
- Risk: high — a wrong envelope or a leaked secret exposes customer database credentials.
- Extra check: dump the SQLite store after the Playwright run and search it for the plain password and host secret; expect zero matches.
