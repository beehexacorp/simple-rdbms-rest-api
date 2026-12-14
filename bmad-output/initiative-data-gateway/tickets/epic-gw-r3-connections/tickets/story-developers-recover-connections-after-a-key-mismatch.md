---
id: 6
type: story
title: "Developers recover connections after a key mismatch"
parent: "epic-gw-r3-connections"
covers: ["REQ-08"]
okrs: []
invariants: ["INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [5]
refined: true
hitl: false
risk: high
---

# Developers recover connections after a key mismatch

## Description

When the key ring cannot decrypt a stored connection (moved server, lost keys), the gateway keeps running, the row shows 🔑 `Credentials unreadable`, and the developer re-enters only that connection string and retests it. There is no data-migration guarantee and no export bundle (decision 2026-12-12).

## Requirements

- **REQ-08 — Flag:** WHILE a connection's data key cannot be unwrapped, the gateway shall return it with `CredentialsReadable=false`, reason `credentials-unreadable` and health `failing`.
- **REQ-08 — Isolate:** IF a call needs the secret of a `credentials-unreadable` connection, THEN the gateway shall return 409 `credentials-unreadable` for that call only.
- **REQ-08 — Others keep working:** WHILE one connection is flagged, the gateway shall serve every other connection normally.
- **REQ-08 — Re-enter:** WHEN a PUT with a matching `If-Match` carries a new string for a flagged connection, the gateway shall encrypt it under a new data key.
- **REQ-08 — Clear the flag:** WHEN a re-entered string is stored, the gateway shall write `CredentialsReadable` as `true`.
- **REQ-08 — Retest needed:** WHEN a re-entered string is stored, the gateway shall write `Reachable` as `unknown` with reason `never-tested`.
- **REQ-08 — Canary reset:** WHEN no connection remains flagged at startup, the gateway shall re-create the canary under the current key ring.
- **REQ-08 — No secrets (INV-19):** The gateway shall keep secrets and decrypted values out of the logs of the startup check and the re-entry.
- **REQ-08 — Unreadable badge:** WHILE `CredentialsReadable` is `false`, the Connections list shall show 🔑 `Credentials unreadable` with the action **Re-enter credentials**.
- **REQ-08 — Re-enter action:** WHEN the developer presses **Re-enter credentials**, the console shall open the edit sheet focused on the connection string.
- **REQ-08 — Design (INV-24):** The badge and the re-entry sheet shall use only `@beehexa/shadcn-vue` components and pass the steiger and design-system checks.

## Invariants & Boundaries

- Binding invariants: `INV-19` (no secret exposure), `INV-24` (console design)
- Must not change: the startup order and the canary check of E02 story 2 (this story adds the connection rows they flag). No change under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the E01 story 1 architecture test).
- Out of scope: passphrase export or import bundle, store-copy job, data migration (deferred); re-running analyze after re-entry (E05).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-08 | Two saved connections; restart on a copy of the data dir with another machine-id | Gateway starts; `/readyz` 200; both listed with health `failing`, reason `credentials-unreadable` | Integration test (fake machine-id); this row also proves the E02 story 2 REQ-03 "flag connections" handoff row |
| REQ-08 | Retest a flagged connection; retest a re-entered connection | 409 `credentials-unreadable`; the re-entered one retests normally | API test |
| REQ-08 | PUT a new string with a matching `If-Match` on one flagged connection | 200; `CredentialsReadable` `true`; `Reachable` `never-tested`; no analyze run; the other connection stays flagged | API test |
| REQ-08 | Re-enter both, then restart | Canary re-created under the current key ring; health `keyRing.canary` `ok` | Integration test |
| REQ-08 | Restart while one connection is still flagged | Canary not overwritten; `keyRing.canary` stays `mismatch` | Integration test |
| INV-19 | Logs during the startup check and the PUT | No secret or decrypted value | Log assertion |
| REQ-08 | Console row of a flagged connection, press **Re-enter credentials** | 🔑 `Credentials unreadable`; the edit sheet opens on the connection-string field | Playwright |
| INV-24 | Badge and re-entry sheet build | Only `@beehexa/shadcn-vue` components; steiger and the design-system check pass | CI lint |

Verify: Start on a copied data dir with another machine-id: the gateway starts, both connections show 🔑 `Credentials unreadable`, and re-entering one clears its flag while the other stays flagged.

## References

- parent — [epic-gw-r3-connections](../epic-gw-r3-connections.md), section Requirements
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#startup-sequence), Startup sequence (canary mismatch, one connection undecryptable)
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#encryption-machine-bound-envelope), sections Encryption and Connection health conditions
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connection-monitor-health), `credentials-unreadable` row
- story — [E02 story 2, key ring](../../epic-gw-r2-system-store/tickets/story-protect-secrets-with-key-ring.md), REQ-03; its "REQ-03 flag connections" Verification row is proven here (handoff)

## Notes

- Decision: 2026-12-12 Repurposed from "Move the gateway with a passphrase export bundle" (Decision A); moved from S0 to S1 (Decision L).
- Decision: 2026-12-14 (Decision N3). Former S1 story 7, now E04 story 6; it waits on story 5 because the re-entry uses the edit sheet and the PUT of story 5 and changes the same row.
- Decision: 2026-12-14 (handoff with E02). E02 story 2 (REQ-03) flags undecryptable connections at startup and keeps the canary while any is flagged; it can prove the flag only once connection rows exist, so this story proves the per-connection flag, the isolation, the re-entry and the canary re-creation.
- Risk: high — a wrong flag blocks working connections, or a missed flag sends a broken secret to the driver.
- Extra check: run the copied-data-dir start with 3 connections, re-enter one, restart, and confirm the other two stay flagged and the canary stays `mismatch`.
