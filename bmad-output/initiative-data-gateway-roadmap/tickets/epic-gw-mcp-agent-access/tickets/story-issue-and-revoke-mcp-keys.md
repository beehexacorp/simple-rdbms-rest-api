---
id: 1
type: story
title: "Issue and revoke MCP API keys"
parent: "epic-gw-mcp-agent-access"
covers: ["REQ-01"]
okrs: []
invariants: ["INV-19", "INV-22"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/07-mcp.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: []
refined: true
hitl: false
risk: medium
---

# Issue and revoke MCP API keys

## Description

Operators issue, list and revoke MCP API keys, optionally limited to some connections, and the `/mcp` endpoint accepts only a valid key that is not revoked. Stories 2 and 3 add their tools to this endpoint.

## Requirements

- **REQ-01 — Issue:** WHEN an operator posts a valid body to `/api/v1/system/mcp-keys`, the gateway shall answer 201 with the new key value.
- **REQ-01 — Hash only:** WHEN the gateway issues a key, the gateway shall store only the SHA-256 hash of the key secret.
- **REQ-01 — Invalid body:** IF the issue body has an invalid name or allowlist, THEN the gateway shall answer a `ValidationProblem` without storing a key.
- **REQ-01 — Unknown connection:** IF the allowlist names a connection that does not exist, THEN the gateway shall answer `connection-not-found` on that list item.
- **REQ-01 — List:** WHEN an operator lists MCP keys, the gateway shall answer through the system-entity list contract without the key value or its hash.
- **REQ-01 — Revoke:** WHEN an operator revokes an active key, the gateway shall set the key's revoked time and answer 204.
- **REQ-01 — Revoke unknown:** IF a revoke names an unknown or already revoked key, THEN the gateway shall answer 404 `mcp-key-not-found`.
- **REQ-01 — Revoke applies:** WHEN the gateway revokes a key, the gateway shall invalidate the key's read-cache entry before it answers.
- **REQ-01 — Refuse key:** IF an `/mcp` request carries a missing, malformed, unknown, wrong-secret or revoked key, THEN the gateway shall answer 401 with an empty body.
- **REQ-01 — No processing:** IF the gateway refuses a key, THEN the gateway shall not pass the request to the MCP handler.
- **REQ-01 — Accept key:** WHEN an `/mcp` request carries a valid key, the gateway shall run the MCP request as that key's caller.
- **REQ-01 — Cached key:** WHILE the system store is unavailable, the gateway shall accept a valid key that is already in the read cache.
- **REQ-01 — Uncached key:** IF the system store is unavailable and the key is not cached, THEN the gateway shall answer 503 `store-unavailable`.
- **REQ-01 — Last used:** WHEN the gateway accepts a key, the gateway shall update the key's last-used time at most once per 60 seconds.
- **REQ-01 — Last used failure:** IF the last-used write fails, THEN the gateway shall complete the MCP call successfully.
- **REQ-01 — Failure log:** IF the last-used write fails, THEN the gateway shall log `mcp.key.touch-failed` with the key id.
- **REQ-01 — Allowlist:** IF a key's allowlist excludes the connection that a tool names, THEN the gateway shall return `connection-not-allowed`.
- **REQ-01 — Listing filter:** WHEN a key with an allowlist reaches a connection listing, the gateway shall omit the connections outside the allowlist.
- **REQ-01 — Host:** The gateway shall serve a stateless streamable-HTTP MCP server at `/mcp` with the server name `beehexa-rdbms`.
- **REQ-01 — No secret exposure (INV-19):** The gateway shall log an MCP key by its key id only, never by value, secret or hash.

Key format, body rules, the filter sequence and the DTOs are in [07 key contract](../../../../arch-data-gateway/detail-design/07-mcp.md#key-contract-and-verification-r7-story-1).

## Invariants & Boundaries

- Binding invariants: INV-19 (no secret exposure), INV-22 (store outage)
- Must not change: the system-entity list contract and the read-through cache kernel of E02; the connection store of E04.
- Out of scope: the MCP tools (stories 2 and 3); the key-management screen (story 4); OAuth or SSO for MCP; key rotation and expiry; editing a key's name or allowlist after issue.

## Verification

Cases run against the gateway test host with the SQLite in-memory store, two saved connections `c-sandbox` and `c-prod`, a fake clock and an in-process MCP client. No database is involved.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC1-1 (Issue, Hash only) | `POST /api/v1/system/mcp-keys` `{"name":"Claude laptop"}` | 201; `Location` ends with the id; `key` matches the 07 pattern and starts with `rk_<id>_`; the stored row holds the secret's SHA-256 and no other copy | API test |
| AC1-2 (Accept key, Host) | AC1-1 key; MCP initialize and `ping` with `X-Mcp-Api-Key` | Initialize names server `beehexa-rdbms`; ping succeeds; `last_used_at` is set | MCP client test |
| AC1-3 (Refuse key, No processing) | No header; `rk_bad`; right id with a wrong secret; unknown id with a well-formed secret | 401 with `Content-Length: 0` each; the MCP handler spy records no call | API test |
| AC1-4 (Revoke, Revoke applies, Revoke unknown) | AC1-1 key: `DELETE …/mcp-keys/{id}`; then `POST /mcp` with the key; then `DELETE` again | 204; 401; 404 `mcp-key-not-found` with `revokedAt` unchanged | API test |
| AC1-5 (Revoke unknown) | `DELETE …/mcp-keys/01JFZZZZZZZZZZZZZZZZZZZZZZ` | 404 ProblemDetails `mcp-key-not-found` | API test |
| AC1-6 (Invalid body, Unknown connection) | `{"name":""}`; a 101-character name; `connectionAllowlist: ["nope"]`; `connectionAllowlist: []` | `ValidationProblem` each: `validation-failed` on `name` twice; `connection-not-found` on `connectionAllowlist[0]`; `validation-failed` on `connectionAllowlist`; no key stored | API test |
| AC1-7 (List) | Keys `a` (active), `b` (revoked), `c` (active, "Codex CI"), created in that order; `GET …/mcp-keys`; `?q=codex`; `?filter={"leftOp":"revoked","condition":"eq","rightOp":true}` | Order `c, b, a`; only `c`; only `b`; no item has `key`, `secret` or `secretHash`; each has `prefix` `rk_<id>_…` | API test |
| AC1-8 (Allowlist, Listing filter) | Key with `connectionAllowlist: ["c-sandbox"]`; access check for `c-prod`; listing filter over both connections | `connection-not-allowed`; only `c-sandbox` remains | Unit test |
| AC1-9 (Last used, Last used failure, Failure log) | AC1-1 key; MCP calls at T, T+30 s and T+61 s; a store write failure injected at T+61 s | One write at T and none at T+30 s; at T+61 s the write is attempted and fails, the call succeeds, and `mcp.key.touch-failed` is logged with the key id | MCP client test |
| AC1-10 (Cached key, Uncached key; INV-22) | AC1-1 key used once; store made unavailable; ping with that key; ping with a second key never used | Success; 503 `store-unavailable` with no MCP processing | MCP client test |
| AC1-11 (No secret exposure; INV-19) | Logs and list responses of AC1-1 … AC1-4 | Neither the full key, the secret nor the hash appears; logs carry the key id | Contract test |

Verify: Issuing a key returns its value once; an in-process MCP client initializes and pings with it; after revoke the same call returns 401 with an empty body.

## References

- parent — [epic-gw-r7-mcp-and-remaining](../epic-gw-mcp-agent-access.md), section Requirements
- design — [07-mcp.md](../../../../arch-data-gateway/detail-design/07-mcp.md#authentication-api-key-until-sso), sections Authentication and Key contract and verification
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l), section Data-plane read cache
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity), MCP key row
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), `mcp-key-not-found`

## Notes

- Decision: 2026-12-14 (Decision N3). Former S5 story 1.
- Decision: 2026-12-14 (source: 07 Authentication, Revoke row; 10 error-code registry). Re-revoking an already revoked key returns 404 `mcp-key-not-found`; the former 204 answer is dropped because the design is canonical.
- Decision: 2026-12-14 (source: 00 Data-plane read cache, row "MCP key"). The cache entry is keyed by the secret hash, not by key id; an uncached key during a store outage returns 503 `store-unavailable`. This story registers the MCP key entry in the E02 story 4 read-through cache kernel (handoff with E02 story 4).
- Decision: 2026-12-14 (source: 07 Authentication, Storage row; 00 Key management, Purposes row). The gateway stores a plain SHA-256 of the 32-character secret, with no pepper and no Data Protection purpose.
- Decision: 2026-12-14 (source: 00 Data model, `rdbms_mcp_keys.revoked_at`). Revoke is soft; the revoked key stays in the list with `revoked` true.
- Decision: 2026-12-14 (source: 08 Pages, row R7 MCP install). The key-management screen (list, New key sheet, Revoke) belongs to the MCP install page of story 4; this story is accepted through the API and an in-process MCP client, and the Verify line uses MCP `ping` because the tools arrive in story 2.
- Decision: 2026-12-14 (sequencing). Cross-epic prerequisites: "2.1" (system store and migrations), "2.4" (list contract and read-through cache kernel), "4.2" (saved connections that the allowlist checks).
- Assumption: `retention-cleanup` deletes no MCP key rows in this plan.
- Risk: medium — a wrong key check lets an unauthorized client reach the data plane, or locks every agent out.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
