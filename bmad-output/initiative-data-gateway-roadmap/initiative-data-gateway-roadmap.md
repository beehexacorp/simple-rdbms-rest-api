---
type: initiative
title: "Data gateway product roadmap: MCP agent access and further dialect adapters"
okrs: ["OKR-3"]
sources:
  - simple-rdbms-rest-api/docs/ProductRoadmap.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/07-mcp.md
after: []
risk: medium
---

# Data gateway product roadmap: MCP agent access and further dialect adapters

## Description

This container holds the data gateway tickets that the user moved out of release 1 on 2026-12-14. They are on the [Product Roadmap](../../docs/ProductRoadmap.md#data-gateway), not in the active plan. Nothing here is scheduled: every entry carries an `unknown`, so `tickets.py next` never offers it. Release 1 is the [data gateway initiative](../initiative-data-gateway/initiative-data-gateway.md) (slices U1–U9, PostgreSQL then Firebird).

## Outcome

When the user brings an item back, its epic and refined stories are ready to re-plan against the shipped release 1, with nothing lost.

## Capabilities

| ID | Capability | Owning Children | OKRs Moved |
| --- | --- | --- | --- |
| CAP-12 | Agent access: MCP tools, MCP API keys, install page, the system mode and the connection environment (PRD [Capabilities Matrix](../prd-data-gateway/prd-data-gateway.md#capabilities-matrix), roadmap) | epic 8 | OKR-3 |
| CAP-13 | Dialect packs beyond release 1: SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+, SQL Server 2008 / 2008 R2; Oracle set aside | epics 10, 12–16 | — |

Roadmap order and folders; `after` lives in [tickets/tickets.toml](tickets/tickets.toml).

| Id | Epic | Folder | Roadmap position | Decision |
| --- | --- | --- | --- | --- |
| 8 | MCP agent access | [epic-gw-mcp-agent-access](tickets/epic-gw-mcp-agent-access/epic-gw-mcp-agent-access.md) | [MCP Agent Access](../../docs/ProductRoadmap.md#mcp-agent-access) | Z2 |
| 10 | SAP SQL Anywhere dialect pack | [epic-gw-dialect-sql-anywhere](tickets/epic-gw-dialect-sql-anywhere/epic-gw-dialect-sql-anywhere.md) | Further dialect adapters, 1 | Z3 |
| 12 | MySQL dialect pack | [epic-gw-dialect-mysql](tickets/epic-gw-dialect-mysql/epic-gw-dialect-mysql.md) | Further dialect adapters, 2 | Z3 |
| 13 | MariaDB dialect pack | [epic-gw-dialect-mariadb](tickets/epic-gw-dialect-mariadb/epic-gw-dialect-mariadb.md) | Further dialect adapters, 3 | Z3 |
| 14 | SQL Server 2012+ dialect pack | [epic-gw-dialect-sql-server](tickets/epic-gw-dialect-sql-server/epic-gw-dialect-sql-server.md) | Further dialect adapters, 4 | Z3 |
| 15 | SQL Server 2008 / 2008 R2 dialect pack | [epic-gw-dialect-sql-server-2008](tickets/epic-gw-dialect-sql-server-2008/epic-gw-dialect-sql-server-2008.md) | Further dialect adapters, 5 | Z3 |
| 16 | Oracle dialect pack (placeholder) | [epic-gw-dialect-oracle](tickets/epic-gw-dialect-oracle/epic-gw-dialect-oracle.md) | Set aside | Z3 (O1) |

## OKRs

| ID | Measure | Baseline | Pass condition | How Measured | Owning Children |
| --- | --- | --- | --- | --- | --- |
| OKR-3 | No agent execution on production in sandbox mode | The legacy API has no agent guard | While the system mode is `sandbox`, no MCP tool executes SQL on a connection whose environment is `production` | Server-side tests for each MCP sample, execute and mutate tool; at the MCP epic's acceptance | epic 8 |

## Invariants

- **INV-16 — System-mode execution rule (roadmap):** IF the system mode is `sandbox` and the connection environment is `production`, THEN the gateway shall refuse each MCP sample, execute and mutate tool call.
- Every release-1 invariant of the [data gateway initiative](../initiative-data-gateway/initiative-data-gateway.md#invariants) applies to these items when they return.

## Done when

- The user brings an item back into a plan; it is then re-planned against the shipped release 1 (its stories are re-checked and re-refined).

## Boundaries

- Non-goal: any release-1 work; release 1 never waits on this container.
- Touch point: release-1 core pipeline, Connect sheet, analyze, playground and store; owner: [initiative-data-gateway](../initiative-data-gateway/initiative-data-gateway.md) epics 19–25.

## References

- roadmap — [docs/ProductRoadmap.md](../../docs/ProductRoadmap.md), sections MCP Agent Access and Further Dialect Adapters
- architecture — [arch-data-gateway.md](../arch-data-gateway/arch-data-gateway.md#decisions-log), decisions Z2 and Z3; [Delivery slices](../arch-data-gateway/arch-data-gateway.md#delivery-slices)
- design — [07-mcp.md](../arch-data-gateway/detail-design/07-mcp.md) (kept whole under a roadmap banner)
- prd — [requirement-id-map.md](../prd-data-gateway/requirement-id-map.md), table "Old epic ids → new epics"

## Notes

- Decision: 2026-12-14 (Decision Z2, user). MCP agent access is on the product roadmap: the MCP tools, MCP API keys, the install page, the system mode and the connection environment, plus OKR-3, its counter-check and INV-16. Old initiative stories 8.1–8.4 moved here with their epic folder (renamed `epic-gw-mcp-agent-access`); old stories 8.5 (Firebird store provider part) and 8.6 (Real-DB claims list) stay in release 1 as stories 25.5 and 25.6.
- Decision: 2026-12-14 (Decision Z3, user). The dialect packs SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+ and SQL Server 2008 / 2008 R2 are on the product roadmap in that order; Oracle is set aside. Their epic folders moved here whole, keeping their ids and refined stories. MySQL's parts now wait on SAP SQL Anywhere's same parts (roadmap order); MariaDB → MySQL and SQL Server 2008 → SQL Server 2012+ stay (code reuse).
- Decision: 2026-12-14 (product owner). Prerequisites on release-1 stories were removed from `after` because `after` cannot name another container; each epic's Notes lists them. Release 1 finishes them before any roadmap item returns.
- Decision: 2026-12-14 (product owner). Every entry carries `unknown` ("On the product roadmap…") so the board never offers it; the user answers it by bringing the item back.
- Decision: 2026-12-14 (product owner). The dialect epics now cover only CAP-13 in this container. Their old PRD epic ids (E10, E12–E16) left the PRD when it was renumbered to E01–E09, and the release-1 capabilities they extend (CAP-7, CAP-10, CAP-11) are owned by the active initiative; each epic's Notes keeps that mapping.
