# Research digest — Oracle dialect

**Answer first.** Skeleton created on 2026-12-14 (Decision O3). This digest will hold the primary-source evidence for the `oracle` dialect: catalog SQL, type map, read and write SQL forms, error codes and driver behaviour. It feeds the [Oracle dialect design](../../arch-data-gateway/detail-design/dialects/oracle.md) and the [dialect epic](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-oracle/epic-gw-dialect-oracle.md). Content is filled in the refinement pass; nothing below is verified yet.

## Sources to read

| Source | Status | Claim IDs |
|---|---|---|
| Oracle Database SQL Language Reference: `FETCH FIRST`, `MERGE`, `RETURNING INTO`, ORA-01796 | To read | — |
| Oracle data dictionary: `ALL_TABLES`, `ALL_VIEWS`, `ALL_TAB_COLUMNS`, `ALL_CONSTRAINTS`, `ALL_CONS_COLUMNS`, `ALL_TAB_COMMENTS` | To read | — |
| ODP.NET Core 23.26.401 documentation: `BindByName`, `OracleDbType`, `OracleDecimal` | To read | — |

## Syntax per area

| Area | Finding | Source | Claim ID |
|---|---|---|---|
| Identifier quoting and case | To research | — | — |
| Parameter style and binding | To research | — | — |
| Page clause (limit) | To research | — | — |
| Keyset seek form and index use | To research | — | — |
| NULL ordering | To research | — | — |
| LIKE escaping | To research | — | — |
| Catalog queries (tables, views, columns, PK, unique, FK, identity, comments, row estimate) | To research | — | — |
| Native type → snapshot type | To research | — | — |
| Insert, update, delete and returned rows | To research | — | — |
| Upsert | To research | — | — |
| Transactions and statement timeout / cancellation | To research | — | — |
| Error codes (connect, schema drift, constraint violations) | To research | — | — |

## Open questions

| Question | Status | Answer |
|---|---|---|
| Ignored for now by user decision O1 (2026-12-14); no question is worked on until the user brings Oracle back | Open | — |
