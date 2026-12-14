---
id: 2
type: story
title: "Protect secrets with a machine-bound key ring"
parent: epic-gw-u2-system-store-and-settings
covers: ["E02-REQ-02", "E02-REQ-03"]
okrs: []
invariants: ["INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/09-structure-fsd-ddd.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [1]
refined: true
hitl: false
risk: high
---

# Protect secrets with a machine-bound key ring

## Description

The gateway protects its secrets with a key ring bound to the machine and kept outside the store, and still starts when the key ring cannot read old secrets; the operator sees the canary state on the console Key ring card.

## Requirements

- **E02-REQ-02 — Key ring location:** The gateway shall persist its key ring under `{dataDir}/keys`, never in the system store.
- **E02-REQ-02 — Windows protector:** WHILE the gateway runs on Windows, the gateway shall protect the key ring with DPAPI LocalMachine.
- **E02-REQ-02 — Linux protector:** WHILE the gateway runs on a Linux host, the gateway shall protect the key ring with the HKDF key from machine-id and `{dataDir}/keys/.secret`.
- **E02-REQ-02 — Container guard:** IF the gateway runs in a container without `RDBMS_MASTER_KEY_FILE` and without `RDBMS_DEV_MODE=true`, THEN the gateway shall exit with `master-key-required`.
- **E02-REQ-02 — Startup order:** The gateway shall load the key ring, open the store, migrate, create the canary if missing, then verify the canary.
- **E02-REQ-02 — Canary creation:** WHEN the store has no canary, the gateway shall create the canary under the current key ring.
- **E02-REQ-03 — Mismatch start:** IF the canary cannot be decrypted at startup, THEN the gateway shall keep starting.
- **E02-REQ-03 — Mismatch health:** IF the canary cannot be decrypted, THEN the gateway shall report `keyRing.canary = mismatch` on the health API.
- **E02-REQ-03 — Readiness on mismatch:** WHILE the canary is mismatched, the gateway shall answer `/readyz` with 200.
- **E02-REQ-03 — Flag connections:** IF the canary cannot be decrypted, THEN the gateway shall flag each connection it cannot decrypt `credentials-unreadable`.
- **E02-REQ-03 — No re-encryption:** WHILE the canary is mismatched, the gateway shall not re-encrypt or overwrite existing protected data.
- **E02-REQ-03 — Key ring card:** The console setup page shall show a Key ring card with the key ring location, the protector and the canary state.
- **E02-REQ-03 — Mismatch guidance:** WHEN health reports a canary mismatch, the Key ring card shall show ⚠️ `Mismatch`, the unreadable-connection count and the backup guidance.

## Invariants & Boundaries

- Binding invariants: INV-19 (no secret exposure)
- Must not change: the store creation, migration and health store section of story 18.1.
- Out of scope: connection rows, their data keys and the re-entry of unreadable connections (U3); the card's link to the filtered connections list arrives with U3.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E02-REQ-02 key ring location | First start on an empty data dir | `{dataDir}/keys` holds a key file; no key material in the store; `/readyz` 200 | Integration test |
| E02-REQ-02 Windows protector, Linux protector | Protector selection with the OS probe stubbed to Windows, then Linux | DPAPI LocalMachine, then the HKDF encryptor; health `keyRing.protector` names the chosen protector | Unit (stubbed OS probe) |
| E02-REQ-02 container guard | Container mode, no master key, no dev mode | Process exits non-zero; the log names `RDBMS_MASTER_KEY_FILE` (`master-key-required`) | Integration test |
| E02-REQ-02 container guard, dev mode | Container mode with `RDBMS_DEV_MODE=true` | Gateway starts with an ephemeral key | Integration test |
| E02-REQ-02 startup order | Startup with a step recorder | Steps run as load key ring → open store → migrate → create canary → verify canary | Unit (step recorder) |
| E02-REQ-02 canary creation | Start twice on the same data dir | `rdbms_canary` row created on the first start and verified on the second; health `canary: ok` | Integration test |
| E02-REQ-03 mismatch start, health, readiness | Copy store and keys, start with a faked other machine-id | Gateway starts; health `keyRing.canary = mismatch`; `/readyz` 200 | Integration test (fake machine-id) |
| E02-REQ-03 no re-encryption | Same mismatch start; compare the canary row before and after | Row unchanged | Integration test |
| E02-REQ-03 flag connections | Handoff: a saved connection under another key ring, then start | The connection shows `credentials-unreadable` | Proven by [story 19.9](../../epic-gw-u3-connect-to-postgresql/tickets/story-developers-recover-connections-after-a-key-mismatch.md) (connection rows arrive in U3) |
| E02-REQ-03 key ring card | Console setup page after a normal start | Card shows location, protector and ✅ `OK` | Playwright |
| E02-REQ-03 mismatch guidance | Console setup page after a mismatch start | ⚠️ `Mismatch`, the unreadable count from health (0 until U3) and "back up the store and `{dataDir}/keys` together" | Playwright |
| INV-19 | Logs and health body after a normal start and a mismatch start | No key material, `.secret` content or master key value | Log assertion + API test |

Verify: Start twice on the same data dir and `/readyz` is 200 with canary OK; then start with a swapped machine-id seed: the gateway still starts, health reports a canary mismatch and the console Key ring card shows ⚠️ Mismatch.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u2-system-store-and-settings/epic-gw-u2-system-store-and-settings.md
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#key-management-and-threat-model-d12), sections Startup sequence, Key management and threat model, Backup and moving to another machine
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#setup-wizard), section Setup wizard (Extra: key ring card)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry (`master-key-required`, `credentials-unreadable`)
- related — [story 19.9](../../epic-gw-u3-connect-to-postgresql/tickets/story-developers-recover-connections-after-a-key-mismatch.md) proves the per-connection flag and the re-entry

## Notes

- Decision: 2026-12-14 (Decision N3). Former S0 story 2; the key ring card moved here from former S0 story 6.
- Decision: 2026-12-14 (handoff with story 19.9, old E04 story 6). This story provides the canary mismatch state and the startup flag step; story 19.9 proves the per-connection `credentials-unreadable` flag and the re-entry once connection rows exist.
- Decision: 2026-12-14 (source: design 08 Setup wizard, Extra row). The Key ring card lives on the setup page; its link goes to the connections list filtered by `health:failing` and arrives with U3.
- Decision: 2026-12-14 (Decision N4). The machine-id and the OS are faked in tests; no second host is needed.
- Risk: high — a key ring mistake makes every stored secret unreadable after a restart or exposes it to a stolen store copy.
- Extra check: copy the data dir to a faked second machine-id and back, then confirm the canary returns to ✅ OK on the original machine-id with no data rewritten.
