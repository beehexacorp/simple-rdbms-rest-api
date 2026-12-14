---
id: 7
type: story
title: "Read SQL for MariaDB"
parent: "epic-gw-dialect-mariadb"
covers: ["REQ-03", "REQ-14", "REQ-15", "REQ-16"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-4", "INV-6", "INV-19", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mariadb.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mysql.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-mariadb.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [1, "12.7"]
refined: true
hitl: false
risk: medium
---

# Read SQL for MariaDB

## Description

An integrator pages a MariaDB table through GraphQL or OData and gets the same SQL and rows as on MySQL, with `uuid` keys paging like any other key; the pack picks the right syntax variant for 10.5–12.x and 13.0+.

## Requirements

- **REQ-03 — Inherited syntax:** The MariaDB syntax shall inherit every MySQL read member and core default without override.
- **REQ-03 — Variant 10.5–12.x:** WHEN `Capabilities.ReturningOn` lacks `update`, the MariaDB pack `SyntaxFor` shall return the standard variant.
- **REQ-03 — Variant 13.0+:** WHEN `Capabilities.ReturningOn` contains `update`, the MariaDB pack `SyntaxFor` shall return the update-returning variant.
- **REQ-03 — Same reads:** The MariaDB pack shall render reads byte-identically in both variants.
- **REQ-14 (OKR-2) — Reused seek goldens:** WHEN CI runs the MySQL read goldens through the MariaDB pack, the golden suite shall match every case byte for byte.
- **REQ-14 (OKR-2) — UUID seek:** WHEN a read pages on a `uuid` key, the MariaDB pack shall bind the filter and seek values as Guid parameters.
- **REQ-15 — Same read SQL:** WHEN the MySQL protocol read goldens run through the MariaDB pack, the pipeline shall produce the same commands as through the MySQL pack.
- **REQ-16 — UUID values:** WHEN a `uuid` cell is read, the MariaDB type mapper shall return a `Guid`.
- **REQ-16 — Inherited values:** WHEN any other cell is read, the MariaDB type mapper shall return the MySQL canonical value.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-2 (snapshot identifiers), INV-4 (deterministic SQL), INV-6 (native type binding), INV-19 (no values in dry run or logs), INV-26 (spec-first tests), INV-27 (real-database tests)
- Must not change: the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md); the MySQL read goldens (reused, never forked).
- Out of scope: the base generator and executor; endpoints and console (R5, R6); write SQL and errors (story 8); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

Reused and MariaDB golden suites are described in the [pipeline golden layout](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#pipeline-golden-layout).

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| RA-1 | Contract (OKR-2) | The 21 MySQL read and protocol golden files M1–M17 and MP1–MP4 of [Read SQL for MySQL](../../epic-gw-dialect-mysql/tickets/story-read-sql-mysql.md#verification) | Run through the MariaDB pack | Every case passes with no file copied or changed |
| MR1 | Contract | G1 input (as M1) with the 12.3.2 server; then with `13.0.2-MariaDB` and its capabilities | Golden run | Both byte-identical to M1 |
| MR2 | Happy (OKR-2) | `devices`: Select `id,name`, filter `id = 0f8fad5b-d9cb-469f-a165-70867728950e`, after `(3f2504e0-4f89-11d3-9a0c-0305e82c3301)`, Limit 50 | Golden run | ``SELECT `id`, `name` FROM `sales`.`devices` WHERE `id` = @p0 AND `id` > @p1 ORDER BY `id` LIMIT 51`` / Guid `uuid` `0f8fad5b-…`, Guid `uuid` `3f2504e0-…` |
| RA-2 | Contract | `ServerInfo` for 10.5.0, 11.8.2, 12.3.2 (`ReturningOn ["insert","delete"]`) and 13.0.2 (`["insert","delete","update"]`) | `SyntaxFor` each | The standard variant for the first three (reference-equal), the update-returning variant for 13.0.2 |
| RA-3 | Contract | Both variants | The RM-2 member calls of the MySQL story | Results equal to the MySQL syntax for both |
| RA-4 | Contract | The MariaDB pack after this story | `Resolve(mariadb, Read)`; `Resolve(mariadb, Write)` | The pack; `dialect-write-not-available` (501) until story 8 ships |
| RA-5 | Contract (INV-1, INV-4) | MR1, MR2 | Golden runner with `LiteralGuard` | Passes; the Guid text never appears in the SQL |
| RA-6 | Happy | MR2 through the pipeline with a scripted connection returning two `devices` rows (uuid text); then MR2 with `DryRun = true` | Run each | Rows carry `id` as `Guid`; both parameters bound as `MySqlDbType VarChar` with the `D` text; the dry run equals MR2, records zero connection calls and holds `@p0`, `@p1` with types and no value |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-03 | MR1, RA-2, RA-3, RA-4 | Two variants with identical read members; registry | Golden test + unit |
| REQ-14 (OKR-2) | RA-1, MR2 | MySQL seek goldens pass unchanged; uuid seek binds Guid parameters | Golden test (no DB) |
| REQ-15 | RA-1 (MP1–MP4) | Same commands for equivalent GraphQL and OData requests | Golden test (no DB) |
| REQ-16 | RA-6 | `uuid` read as Guid through the pipeline | Integration (mocked driver) |
| INV-1, INV-4 | RA-5 | Values only as parameters; same SQL on every run | Golden assertion |
| INV-2 | MR1, MR2 | Every identifier comes from the fixture snapshot, quoted | Golden test |
| INV-6 | RA-6 | The `uuid` native type binds as its `D` text | Integration (mocked driver) |
| INV-19 | RA-6 | No parameter value in the dry-run output | Integration |
| INV-26 | Default test command | Every case above passes with no database; the real-DB case is skipped by its trait | CI default run |
| INV-27 | Designated real-DB test RDB-MA-3 (opt-in `[Trait("Category","RealDb")]`, runs only on a DevOps environment the user designates), on MariaDB 12.3 LTS. The test creates `gw_rdb_<runId>_orders` (120 rows with NULLs) and `gw_rdb_<runId>_devices` (uuid PK) and runs M1, M7, M9, M12 and MR2 for real; any `NO_BACKSLASH_ESCAPES` case runs only on a server whose mode DevOps configured, and the test never changes `sql_mode` | The MySQL reference row sequence is returned, NULLs included; `LIKE … ESCAPE '\|'` matches literally; a `uuid` value reads as an RFC 4122 string and the uuid seek pages without gaps. Afterwards both tables are dropped and Q-MY-TAB `SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME LIKE 'gw\|_rdb\|_<runId>\|_%' ESCAPE '\|'` returning 0 is reported as the cleanup evidence | Real-DB test (opt-in) |

Verify: The MySQL read and protocol goldens pass unchanged through the MariaDB pack, the uuid golden binds Guid parameters, and `SyntaxFor` returns the update-returning variant only for 13.0+ capabilities.

## References

- parent — [epic-gw-dialect-mariadb](../epic-gw-dialect-mariadb.md), section Requirements
- design — [MariaDB dialect design](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#syntax-per-area), sections Syntax per area, [Read contract](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#read-contract) and [Pipeline golden layout](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#pipeline-golden-layout)
- design — [MySQL dialect design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#syntax-per-area), inherited read syntax
- design — [05-cursor-pagination.md](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form), [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md), [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#testing-at-the-seams)
- research — [MariaDB dialect digest](../../../../research-data-gateway/digests/dialect-mariadb.md) (MA-3, MA-9, MA-13 … MA-15, MA-20)
- sibling — [Read SQL for MySQL](../../epic-gw-dialect-mysql/tickets/story-read-sql-mysql.md) (reused goldens M1–M17, MP1–MP4)
- claims — [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#cleanup-evidence-queries), RDB-MA-3, Q-MY-TAB

## Notes

- Waits on 1 (Analyze), `3.5` (base read generator), `3.8` (golden harness), `6.3` (cursor codec, through the reused MySQL paging case) and `12.7` (Read SQL for MySQL, whose syntax and goldens this story reuses) because: these entry pins are the real prerequisites of the cases above.
- Decision: 2026-12-14 (MySQL reuse). This story inherits every MySQL read member and runs the MySQL read and protocol goldens unchanged; paging, binding of MySQL types and the dry run are the same code paths as MySQL RM-5 … RM-8.
- Decision: 2026-12-14 (OKR-2 owner). This story owns the MariaDB golden seek SQL measurement of OKR-2 (PRD OKR row, "each dialect pack's Read SQL story").
- Decision: 2026-12-14 (source: [MariaDB design](../../../../arch-data-gateway/detail-design/dialects/mariadb.md), `SyntaxFor` variants row). Two variants, 10.5–12.x and 13.0+ (13.0 added `UPDATE … RETURNING`, MA-3); reads are identical in both.
- Decision: 2026-12-14 (P1 consolidation). `GoldenSuite.Folder` accepts a sub-path, so the MariaDB suite reuses the MySQL files without copying them.
- Decision: 2026-12-14 (Decision P1). Replaces former stories 2 and 4 (GraphQL and OData reads).
- Assumption: until story 8 ships the error map, a read on a drifted MariaDB schema returns `database-error` instead of `schema-drift`.
- Risk: medium — a variant or uuid binding defect returns wrong pages to integrators, but every case is golden-tested.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
