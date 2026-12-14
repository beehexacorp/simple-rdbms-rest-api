---
id: 9
type: story
title: "Developers recover connections after a key mismatch"
parent: epic-gw-u3-connect-to-postgresql
covers: ["E03-REQ-16"]
okrs: []
invariants: ["INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [6]
refined: true
hitl: false
risk: high
---

# Developers recover connections after a key mismatch

## Description

When the key ring cannot decrypt a stored connection (moved server, lost keys), the gateway keeps running, the row shows 🔑 `Credentials unreadable`, and the developer re-enters only that connection string and retests it. There is no data-migration guarantee and no export bundle (decision 2026-12-12). The story is accepted on PostgreSQL connections with the mocked Npgsql driver.

## Requirements

- **E03-REQ-16 — Flag:** WHILE a connection's data key cannot be unwrapped, the gateway shall return it with `CredentialsReadable=false`, reason `credentials-unreadable` and health `failing`.
- **E03-REQ-16 — Isolate:** IF a call needs the secret of a `credentials-unreadable` connection, THEN the gateway shall return 409 `credentials-unreadable` for that call only.
- **E03-REQ-16 — Others keep working:** WHILE one connection is flagged, the gateway shall serve every other connection normally.
- **E03-REQ-16 — Re-enter:** WHEN a PUT with a matching `If-Match` carries a new string for a flagged connection, the gateway shall encrypt it under a new data key.
- **E03-REQ-16 — Clear the flag:** WHEN a re-entered string is stored, the gateway shall write `CredentialsReadable` as `true`.
- **E03-REQ-16 — Retest needed:** WHEN a re-entered string is stored, the gateway shall write `Reachable` as `unknown` with reason `never-tested`.
- **E03-REQ-16 — Canary reset:** WHEN no connection remains flagged at startup, the gateway shall re-create the canary under the current key ring.
- **E03-REQ-16 — No secrets (INV-19):** The gateway shall keep secrets and decrypted values out of the logs of the startup check and the re-entry.
- **E03-REQ-16 — Unreadable badge:** WHILE `CredentialsReadable` is `false`, the Connections list shall show 🔑 `Credentials unreadable` with the action **Re-enter credentials**.
- **E03-REQ-16 — Re-enter action:** WHEN the developer presses **Re-enter credentials**, the console shall open the edit sheet focused on the connection string.
- **E03-REQ-16 — Design (INV-24):** The badge and the re-entry sheet shall use only `@beehexa/shadcn-vue` components and pass the steiger and design-system checks.

## Invariants & Boundaries

- Binding invariants: `INV-19` (no secret exposure), `INV-24` (console design)
- Must not change: the startup order and the canary check of story 18.2 (this story adds the connection rows they flag). No change under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: passphrase export or import bundle, store-copy job, data migration (deferred); re-running analyze after re-entry (U4, story 20.1).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E03-REQ-16 | Two saved PostgreSQL connections; restart on a copy of the data dir with another machine-id | Gateway starts; `/readyz` 200; both listed with health `failing`, reason `credentials-unreadable` | Integration test (fake machine-id); this row also proves the story 18.2 E02-REQ-03 "Flag connections" handoff row |
| E03-REQ-16 | Retest a flagged connection; retest a re-entered connection (mocked Npgsql driver answering `19.0`) | 409 `credentials-unreadable` with no driver open; the re-entered one retests to `Reachable` `true` | API test (mocked driver) |
| E03-REQ-16 | PUT a new string with a matching `If-Match` on one flagged connection | 200; `CredentialsReadable` `true`; `Reachable` `never-tested`; no analyze run; the other connection stays flagged | API test |
| E03-REQ-16 | Re-enter both, then restart | Canary re-created under the current key ring; health `keyRing.canary` `ok` | Integration test |
| E03-REQ-16 | Restart while one connection is still flagged | Canary not overwritten; `keyRing.canary` stays `mismatch` | Integration test |
| INV-19 | Logs during the startup check and the PUT | No secret or decrypted value | Log assertion |
| E03-REQ-16 | Console row of a flagged PostgreSQL connection, press **Re-enter credentials**, enter the string, save, then **Retest** | 🔑 `Credentials unreadable`; the edit sheet opens on the connection-string field; after the save the row shows ⚪ `Not tested`, then ✅ `Connected` with version 19.0; the other row stays 🔑 | Console (Playwright) |
| INV-24 | Badge and re-entry sheet build | Only `@beehexa/shadcn-vue` components; steiger and the design-system check pass | CI lint |

Verify: Start on a copied data dir with another machine-id: the gateway starts, both PostgreSQL connections show 🔑 `Credentials unreadable` in the console, and re-entering one clears its flag while the other stays flagged.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#startup-sequence), Startup sequence (canary mismatch, one connection undecryptable)
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#encryption-machine-bound-envelope), sections Encryption and Connection health conditions
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connection-monitor-health), `credentials-unreadable` row
- story — [story 18.2, key ring](../../epic-gw-u2-system-store-and-settings/tickets/story-protect-secrets-with-key-ring.md), E02-REQ-03; its "Flag connections" Verification row is proven here (handoff)

## Notes

- Decision: 2026-12-12 Repurposed from "Move the gateway with a passphrase export bundle" (Decision A); moved from S0 to S1 (Decision L).
- Decision: 2026-12-14 (Decision N3). Former S1 story 7, then old E04 story 6, now story 19.9; it waits on story 19.6 because the re-entry uses the edit sheet and the PUT of story 19.6 and changes the same row.
- Decision: 2026-12-14 (handoff with U2). Story 18.2 (E02-REQ-03) flags undecryptable connections at startup and keeps the canary while any is flagged; it can prove the flag only once connection rows exist, so this story proves the per-connection flag, the isolation, the re-entry and the canary re-creation.
- Decision: 2026-12-14 (Decision Z4). Accepted in the console on PostgreSQL connections with the mocked Npgsql driver; the fake pack stays a unit-test seam.
- Risk: high — a wrong flag blocks working connections, or a missed flag sends a broken secret to the driver.
- Extra check: run the copied-data-dir start with 3 connections, re-enter one, restart, and confirm the other two stay flagged and the canary stays `mismatch`.
