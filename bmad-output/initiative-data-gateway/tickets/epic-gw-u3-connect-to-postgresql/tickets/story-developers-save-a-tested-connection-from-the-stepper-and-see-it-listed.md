---
id: 5
type: story
title: "Developers save a tested connection from the stepper and see it listed"
parent: epic-gw-u3-connect-to-postgresql
covers: ["E03-REQ-07", "E03-REQ-08", "E03-REQ-09", "E03-REQ-10"]
okrs: []
invariants: ["INV-18", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md"]
after: [4, "18.2", "18.4"]
refined: true
hitl: false
risk: high
---

# Developers save a tested connection from the stepper and see it listed

## Description

After a successful test, the stepper saves the connection: the gateway opens the target once to detect the server and complete the connection string, then stores the completed string encrypted under the machine key ring (Decision Y9). The new row appears in the Connections list as ⚪ `Not tested` with the detected version. Saving starts no analyze run, and the list shows no secret. The story is accepted on PostgreSQL with the mocked Npgsql driver.

## Requirements

- **E03-REQ-07 — Save only:** WHEN `POST /api/v1/connections` carries a valid body, the gateway shall store the connection and return 201 with `Location` and a redacted body.
- **E03-REQ-07 — Detect and complete (Decision Y9):** WHEN `POST /api/v1/connections` carries a valid body, the gateway shall open the target once and run `DetectAsync` and `IConnectionProvider.Complete`.
- **E03-REQ-07 — Store completed string:** WHEN detection succeeds, the gateway shall store the completed connection string with `server_version` and `capabilities`.
- **E03-REQ-07 — Save open failure:** IF the open or the detection fails, THEN the gateway shall return the same categorized 422 code as `/connect` and store nothing.
- **E03-REQ-07 — No analyze (INV-18):** WHEN a connection is created, the gateway shall not start an analyze run.
- **E03-REQ-07 — Not tested:** WHEN a connection is created, the gateway shall write the `Reachable` condition as `unknown` with reason `never-tested`.
- **E03-REQ-07 — Credentials readable:** WHEN a connection is created, the gateway shall write the `CredentialsReadable` condition as `true`.
- **E03-REQ-07 — Health unknown:** WHEN a connection is created, the gateway shall set its advisory health to `unknown`.
- **E03-REQ-07 — Parse:** IF the connection string fails the pack's parse or allowlist, THEN the gateway shall return 400 with the pack's code.
- **E03-REQ-07 — Name taken:** IF the name already exists, THEN the gateway shall return 409 `connection-name-taken`.
- **E03-REQ-07 — Envelope:** The gateway shall encrypt each connection string with AES-GCM under a random per-connection 256-bit data key.
- **E03-REQ-07 — Row binding:** The gateway shall use the connection id as the AES-GCM associated data.
- **E03-REQ-07 — Wrapped key:** The gateway shall wrap each data key with the machine key ring under purpose `rdbms.conn-dek.v1`.
- **E03-REQ-07 — No secrets (INV-19):** The gateway shall return only the redacted connection string in every connection response.
- **E03-REQ-07 — No environment field (Decision Z2):** The create request, the `ConnectionDto` and the `R3_Connections` migration shall carry no `environment` field or column.
- **E03-REQ-10 — Search text on create:** WHEN a connection is created, the gateway shall write its normalized search text in the same transaction.
- **E03-REQ-09 — First page:** WHEN `GET /api/v1/connections` has no query parameters, the gateway shall return the first 50 connections ordered by `name:asc`.
- **E03-REQ-08 — Save step:** WHEN step 1 is `Done`, the console shall run the save call as step 2 of the stepper.
- **E03-REQ-08 — Save failed:** IF the save call returns a problem, THEN the console shall stop at step 2 and show its code and safe message.
- **E03-REQ-08 — Retry save:** WHEN the developer presses **Retry save**, the console shall re-run step 2 without a new connect call.
- **E03-REQ-09 — List row:** The Connections list shall show the name, dialect, redacted host and database, version, status badge and "Last connected" of each connection.
- **E03-REQ-09 — Not tested badge:** WHILE `Reachable` is `unknown`, the list shall show ⚪ `Not tested` for that row.
- **E03-REQ-09 — New row:** WHEN step 2 is `Done`, the console shall show the saved connection in the list.
- **E03-REQ-09 — Design (INV-24):** The list and step 2 shall use only `@beehexa/shadcn-vue` components and pass the steiger and design-system checks.

## Invariants & Boundaries

- Binding invariants: `INV-18` (one operation per endpoint), `INV-19` (no secret exposure), `INV-24` (console design)
- Must not change: the key ring and canary of story 18.2 (use them, do not change them). No change under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: get, replace, retest and delete (story 19.6); the policy PATCH and its read-only view (story 19.7); search, filter and Load more (story 19.8); the `Analyzed` condition (story 20.1); the connection environment (roadmap with MCP, Decision Z2).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E03-REQ-07 | Create a PostgreSQL connection; the mocked Npgsql driver answers `19.0` | 201 with `Location`; store row ciphertext ≠ plaintext; `rdbms_conn_keys` row present | Integration test (SQLite store) |
| E03-REQ-07, INV-18 | Create a PostgreSQL connection from `Host=db;Database=erp;Username=gw;Password=s3cret` | 201; exactly one driver open; the decrypted stored string equals the completed canonical string (with `Timeout=10` and the other forced settings); `server_version` `19.0` stored; health `unknown`; `Reachable` `unknown/never-tested`; `CredentialsReadable` `true`; no analyze run | API test (driver spy) |
| E03-REQ-07 | Create where the scripted open fails `connect-network-unreachable` | 422 `connect-network-unreachable`; no connection row and no `rdbms_conn_keys` row | API test (driver spy) |
| E03-REQ-07 | Create with an unknown key; create with a duplicate name | 400 `connection-string-key-not-allowed`; 409 `connection-name-taken`; no new row | API test |
| E03-REQ-07 No environment field | Create with an extra `environment: "sandbox"` property; list the columns of the migrated `rdbms_connections` table | 201 whose body has no `environment` property; the table has no `environment` column | API test + migration test |
| INV-19 | Store dump read on a host with another machine-id; every 201 body | Ciphertext cannot be decrypted; no body holds the password | Integration test |
| E03-REQ-10 | Create 'Kho hàng' | Search text row holds `kho hang` in the same transaction | Integration test |
| E03-REQ-09 | 3 saved connections; `GET /api/v1/connections` | `items` in `name:asc` order; no password; `pageInfo` present | API test |
| E03-REQ-08, E03-REQ-09 | Connect a PostgreSQL connection through steps 1–2 (mocked Npgsql driver answering `19.0`) | Both steps ✅ `Done` with elapsed times; the new row shows ⚪ `Not tested` with version 19.0 | Console (Playwright) |
| E03-REQ-08 | Save fails `connection-name-taken`, rename, **Retry save** | Step 2 ❌ with the code, then ✅; exactly one `POST /connect` in the network log | Console (Playwright) |
| INV-24 | Connections list and step 2 build | Only `@beehexa/shadcn-vue` components; steiger and the design-system check pass | CI lint |

Verify: In the console, connect and save a PostgreSQL connection through the stepper against the mocked Npgsql driver; the list shows it as ⚪ `Not tested` with version 19.0, the stored row holds only ciphertext of the completed string, and a save whose open fails stores nothing.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#encryption-machine-bound-envelope), sections Encryption, Connection health conditions, API contract
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections), sections Connections and Connect flow
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity)
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12), migration `R3_Connections`
- story — [story 18.2, key ring](../../epic-gw-u2-system-store-and-settings/tickets/story-protect-secrets-with-key-ring.md); [story 18.4, list kernel](../../epic-gw-u2-system-store-and-settings/tickets/story-read-and-change-runtime-settings.md); [story 19.4, PostgreSQL pack](story-developers-test-a-postgresql-connection-string-from-the-connect-sheet.md)

## Notes

- Decision: 2026-12-14 (Decision N3). Re-sliced into a vertical journey: create and the connection conditions written at create (former story 2), step 2 of the stepper and the Connections list without search (former story 5). Get, replace, retest and delete moved to story 19.6.
- Decision: 2026-12-14 (source: [01 health conditions](../../../../arch-data-gateway/detail-design/01-connections.md#connection-health-conditions-decision-2026-12-12)). Nothing writes `Connected` at save: after test → save the row shows ⚪ `Not tested` with the version detected at save (Decision Y9), and Retest (story 19.6) turns it ✅ `Connected`. Create writes `Reachable` `never-tested` only; the `Analyzed` condition and its `never-analyzed` reason arrive in U4 (story 20.1).
- Decision: 2026-12-14 (Decision Y9, user; closes epic open question S2; [01 API contract](../../../../arch-data-gateway/detail-design/01-connections.md#api-contract)). Save stores the completed connection string: `POST` opens the target once, runs `DetectAsync` and `IConnectionProvider.Complete`, and stores the completed string with the detected version; a failed open or detect returns the categorized 422 code and stores nothing. `/connect` (story 19.3) only displays the redacted form, and Retest (story 19.6) does not re-store the string. The open is part of the save operation, not a chained call, so INV-18 holds: the console still orchestrates test → save → analyze.
- Decision: 2026-12-14. Connection rows need the key ring of story 18.2 and the list kernel of story 18.4 (`after` "18.2", "18.4"); a new connection has no read-cache entry, so create invalidates nothing.
- Decision: 2026-12-14 (Decision Z2; [00 data model](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12), [01 API contract](../../../../arch-data-gateway/detail-design/01-connections.md#api-contract)). The connection environment is roadmap with MCP: `POST /api/v1/connections` and `ConnectionDto` have no `environment` field, and the release-1 `R3_Connections` migration has no `environment` column; the roadmap `R7_Mcp` migration adds it when MCP returns.
- Decision: 2026-12-14 (Decision Z4). Accepted on PostgreSQL with the mocked Npgsql driver (story 19.4 pack); the fake pack stays a unit-test seam. The Firebird save is checked in U9.
- Risk: high — a wrong envelope or a leaked secret exposes customer database credentials.
- Extra check: dump the SQLite store after the Playwright run and search it for the plain password and host secret; expect zero matches.
