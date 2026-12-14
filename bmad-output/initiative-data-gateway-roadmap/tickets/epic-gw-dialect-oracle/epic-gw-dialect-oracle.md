---
type: epic
title: "Oracle dialect pack"
parent: initiative-data-gateway-roadmap
covers: ["CAP-13"]
okrs: []
invariants: ["INV-19", "INV-5", "INV-7", "INV-1", "INV-2"]
sources:
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/oracle.md
  - simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-oracle.md
companions: []
after: []
refined: false
risk: high
---

# Oracle dialect pack

> **On the product roadmap, not in release 1 (Decision Z3, 2026-12-14).** See [Further Dialect Adapters](../../../../docs/ProductRoadmap.md#further-dialect-adapters) and the [roadmap container](../../initiative-data-gateway-roadmap.md). Not scheduled; the content below is kept as refined before the decision.

## Description

The Oracle dialect pack (Decision P1, [13](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)): the only Oracle-specific code, plugged into the dialect-neutral [core pipeline](../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md). Four stories, in build order: connect (`IConnectionProvider`), Analyze (`ISchemaReader`, `ITypeMapper`), read SQL (`ISqlSyntax` read parts) and write SQL with errors (`ISqlSyntax` write and upsert forms, `IErrorMapper`). GraphQL and OData reach the pack as the same QueryIR, so no story is split by protocol; a small set of protocol requests is tested through the pack. Plan slot 9 of Firebird (1) → SAP SQL Anywhere (2) → PostgreSQL (3) → MySQL (4) → MariaDB (5) → SQL Server 2012+ (6) → other Linux-installable engines in the PRD list (7, none today) → SQL Server 2008 / 2008 R2 (8); Oracle (9) ignored for now (Decision O1).

## Outcome

Placeholder: ignored for now by user decision O1 (2026-12-14).

## Invariants

PRD invariants this placeholder will bind once the user brings Oracle back ([initiative Invariants](../../../initiative-data-gateway/initiative-data-gateway.md#invariants)):

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-5 — Page size:** IF a request asks for more than 1,000 rows per page or more than the connection's `maxPageSize`, THEN the gateway shall reject the request with `page-size-exceeded`.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.

## Requirements

PRD trace: E16 (placeholder; owns nothing until the user brings Oracle back, OQ-5); when scheduled, CAP-13, CAP-7, CAP-10, CAP-11, INV-1, INV-2, INV-4, INV-6, INV-12, INV-13, INV-15, INV-19, INV-26, INV-27 ([PRD](../../../prd-data-gateway/prd-data-gateway.md)).

- **REQ-01 — Connect Oracle.** The pack's `IConnectionProvider` shall parse, allowlist, force settings on and redact a Oracle connection string, detect the server version into `ServerInfo` and `Capabilities` (version variants included), and map connect failures to the categorized codes, behind the neutral `/api/v1/connect` endpoint.
- **REQ-02 — Analyze Oracle.** The pack's `ISchemaReader` shall read the Oracle catalog into the normalized snapshot and compute the drift fingerprint, and its `ITypeMapper` shall map every native type to a snapshot `ScalarType` (and so to a GraphQL scalar and an EDM type).
- **REQ-03 — Read SQL.** The pack's `ISqlSyntax` read parts shall make the core base generator emit one parameterized Oracle `SELECT` for any validated select QueryIR, from GraphQL or OData, per version variant.
- **REQ-04 — Write SQL and errors.** The pack's `ISqlSyntax` write and upsert forms shall make the core base generator emit parameterized Oracle DML with its returned-row strategy, and its `IErrorMapper` shall map driver errors to gateway codes.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **6** [Connect to Oracle](tickets/story-connect-oracle.md) | Driver, connection-string parse/allowlist/redaction, `DetectAsync` → `Capabilities`, connect error codes | REQ-01 | INV-19, INV-7 | none |
| **1** [Analyze Oracle](tickets/story-analyze-oracle.md) | `ISchemaReader` catalog SQL + fingerprint, `ITypeMapper`, SDL/CSDL fragment goldens | REQ-02 | INV-19, INV-5, INV-7, INV-1, INV-2 | none |
| **7** [Read SQL for Oracle](tickets/story-read-sql-oracle.md) | `ISqlSyntax` read parts; IR → SQL goldens per variant; GraphQL and OData → SQL through the pack | REQ-03 | INV-19, INV-5, INV-7, INV-1, INV-2 | none |
| **8** [Write SQL and errors for Oracle](tickets/story-write-sql-oracle.md) | `ISqlSyntax` insert/update/delete/upsert forms, returned-row strategy, data-plane `IErrorMapper` | REQ-04 | INV-19, INV-5, INV-7, INV-1, INV-2 | none |

Rows are in build order; story numbers are permanent ids.

## Done when

- Not scheduled while Oracle is ignored (Decision O1); no Done-when criterion applies until the user brings Oracle back.

## Boundaries

- Non-goal: the dialect-neutral translators, validator, base generator, executor and golden harness (core pipeline); endpoints, cursor codec, playground and SDL/CSDL generators (R3–R6); MCP tools (R7).
- Non-goal: Audit, Telemetry, Rate limit, Blacklist, IAM integration & secure requests/connections (deferred to a later plan, decision 2026-12-12).
- Non-goal: legacy service changes; any task that installs or administers a database server (Decision O2).

## References

- design — [13 core pipeline and dialect packs](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md)
- research — [Oracle dialect digest](../../../research-data-gateway/digests/dialect-oracle.md)
- design — [Oracle dialect design](../../../arch-data-gateway/detail-design/dialects/oracle.md)
- design — [02 QueryIR, validator rules and upsert contract](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md)
- design — [01-connections.md](../../../arch-data-gateway/detail-design/01-connections.md), [03-graphql.md](../../../arch-data-gateway/detail-design/03-graphql.md), [04-odata.md](../../../arch-data-gateway/detail-design/04-odata.md), [05-cursor-pagination.md](../../../arch-data-gateway/detail-design/05-cursor-pagination.md), [06-analyze-and-annotations.md](../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md)
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md)

## Notes

- Ignored for now by user decision O1 (2026-12-14); not refined or scheduled until the user brings it back.
- Decision: 2026-12-14 (Decision P1, approved). Re-cut from the five stories of Decision O3 (Analyze plus one read and one write story per protocol) to four dialect-pack stories, and retitled "Oracle dialect pack". Story 6 Connect moved in from story 7 of the former epic R3.1 `epic-gw-r3-1-connect-dialects`; story 1 Analyze is kept; story 7 Read SQL replaces former stories 2 and 4; story 8 Write SQL and errors replaces former stories 3 and 5. Ids 2–5 are not reused (`next_id = 9`). All four stories are `refined: false` while Oracle is ignored.
- Decision: 2026-12-14 (Decision O1). Plan slot 9. The matching Firebird story comes first in plan order.
- Decision: 2026-12-14 (Decision Q1, product owner). The epic sits under [initiative-data-gateway](../../../initiative-data-gateway/initiative-data-gateway.md) as E16 with no `after`: it is scheduled after nothing. Each entry carries an `unknown` ("does the user bring Oracle back?"), so the board never offers it. When Oracle comes back, its entries get the same pins as the other packs (core stories 1, 5, 6, 7 and 8, E04 story 1, E05 stories 2 and 3, E06 story 3).
- Correction (2026-12-14): an `unknown` does not keep an unrefined entry with no unmet `after` off the board (`tickets.py next` lists it under `ready_to_refine`), so story 6 (Connect to Oracle) now carries the Connect pins of the other packs (core stories 1 and 7, E04 story 1) and the epic declares `after` epics E03 and E04. The other pins still wait until Oracle comes back. Once core stories 1 and 7 and E04 story 1 are done, `next` lists story 6 under `ready_to_refine`, and refining it starts with its `Unknown:` question.
- To refine (epic): fill the [research digest](../../../research-data-gateway/digests/dialect-oracle.md) from the listed sources; confirm every row of the [dialect design](../../../arch-data-gateway/detail-design/dialects/oracle.md) and list its `SyntaxFor(ServerInfo)` variants; answer its open questions; then refine stories 1, 7 and 8 in build order.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from the engine's official spec and syntax; a missing test environment never blocks work. Unit tests mock drivers and assert generated SQL against the dialect spec (golden SQL). Database environments are prepared by DevOps and handed over by the user; this plan contains no task to install, download, start or administer database servers, containers or VMs. A real-database test is opt-in (`[Trait("Category","RealDb")]`, skipped by default) and runs only when the user provides a DevOps environment and designates the test; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. See the [spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- Decision: 2026-12-14 (Decision Z3, user). This epic is on the product roadmap, not in release 1; it moved from `initiative-data-gateway` to `initiative-data-gateway-roadmap` with its stories and ids. Every entry carries an `unknown`, so the board never offers it until the user brings it back.
- Decision: 2026-12-14 (product owner). Release-1 prerequisites removed from `after` because they live in another container (new refs in `initiative-data-gateway`): story 6 waited on 19.1, 19.2, 19.3. Re-pin them when the epic returns.
