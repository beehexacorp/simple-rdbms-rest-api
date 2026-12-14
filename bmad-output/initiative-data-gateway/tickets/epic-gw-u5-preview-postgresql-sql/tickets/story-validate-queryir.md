---
id: 1
type: story
title: "Validate QueryIR against the snapshot, policy and capabilities"
parent: epic-gw-u5-preview-postgresql-sql
covers: ["E05-REQ-01"]
okrs: []
invariants: ["INV-2", "INV-5", "INV-8", "INV-10", "INV-11", "INV-12", "INV-13", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: ["19.1"]
refined: true
hitl: false
risk: high
---

# Validate QueryIR against the snapshot, policy and capabilities

## Description

One validator checks every QueryIR, from GraphQL or OData, against the schema snapshot, the connection policy and the pack capabilities, so no unsafe or oversized request reaches SQL generation. It returns the request unchanged or one registry error code.

## Requirements

- **E05-REQ-01 — Valid IR:** WHEN a QueryIR passes every rule, the validator shall return it unchanged.
- **E05-REQ-01 — Rule order:** WHEN a QueryIR breaks several rules, the validator shall return only the first failure in the [13a validator](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#validator) order.
- **E05-REQ-01 — Unknown table:** IF the table is missing from the snapshot or hidden, THEN the validator shall return `unknown-table`.
- **E05-REQ-01 — Writes disabled:** IF a write arrives while `policy.AllowWrites` is false, THEN the validator shall return `writes-disabled`.
- **E05-REQ-01 — Read-only table:** IF an insert, update or delete targets a view, a table without PK or a table whose `TransactionalWrites` is false, THEN the validator shall return `table-read-only`.
- **E05-REQ-01 — Upsert target:** IF an upsert targets a view, a table without PK or a table whose `TransactionalWrites` is false, THEN the validator shall return `upsert-not-supported`.
- **E05-REQ-01 — Unknown column:** IF a column is missing, hidden or unsupported, THEN the validator shall return `unknown-column` naming that column.
- **E05-REQ-01 — Write columns:** IF a write breaks the V5 column rules of 13a, THEN the validator shall return `validation-failed`.
- **E05-REQ-01 — Upsert key:** IF an upsert row omits a non-identity PK column or holds a null PK value, THEN the validator shall return `validation-failed`.
- **E05-REQ-01 — Upsert identity key:** WHEN an upsert row omits a single-column identity PK, the validator shall accept the request unchanged.
- **E05-REQ-01 — Supplied identity:** WHEN an insert or upsert row supplies an identity column, the validator shall accept any supplied value, `0` included.
- **E05-REQ-01 — Type mismatch:** IF a value, a Json or Xml comparison or a `Like` breaks rule V6, THEN the validator shall return `type-mismatch`.
- **E05-REQ-01 — Null comparison:** IF a comparison or an `In` item holds a null value, THEN the validator shall return `use-is-null`.
- **E05-REQ-01 — Empty list:** IF an `In` node holds no values, THEN the validator shall return `empty-in-list`.
- **E05-REQ-01 — Complexity:** IF a filter has over 100 nodes or an `In` over 500 values, THEN the validator shall return `query-too-complex`.
- **E05-REQ-01 — Unbounded write:** IF an update or delete has no `Where`, THEN the validator shall return `unbounded-write`.
- **E05-REQ-01 — Ambiguous upsert:** IF the pack's upsert matches any unique key and the table has another unique key, THEN the validator shall return `upsert-ambiguous-key`.
- **E05-REQ-01 — Page size:** IF a select asks for more rows than `policy.MaxPageSize`, THEN the validator shall return `page-size-exceeded`.
- **E05-REQ-01 — Bad limit:** IF a select has a `Limit` or a `TotalCap` below 1, THEN the validator shall return `validation-failed`.
- **E05-REQ-01 — Count disabled:** IF a select asks for a total count while `policy.AllowCount` is false, THEN the validator shall return `count-disabled`.
- **E05-REQ-01 — Cursor column:** IF an order column is Binary, Json, Xml or a LOB, THEN the validator shall return `cursor-column-type`.
- **E05-REQ-01 — Single page:** IF a select with a cursor targets a single-page table, THEN the validator shall return `cursor-requires-unique-key`.
- **E05-REQ-01 — Cursor length:** IF the cursor holds a different number of values than the order, THEN the validator shall return `cursor-invalid`.
- **E05-REQ-01 — Insert write limit:** IF an insert carries more than 1,000 rows, THEN the validator shall return `write-limit-exceeded` before any SQL generation.
- **E05-REQ-01 — Limit payload:** WHEN the validator returns `write-limit-exceeded`, it shall set `limit` to 1,000 and `affected` to the request's row count.
- **E05-REQ-01 — Pure:** The validator shall read only its inputs and open no connection.
- **E05-REQ-01 — No values:** The validator shall never put a request value in an error message or target.

The rules, their numbers and their order are in [13a validator](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#validator); [02 validator rules](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#validator-rules) states the same V1–V15 rules in the same order (Decision Y5).

## Acceptance criteria

All inputs are QueryIR built with `QueryIrBuilder` against the fixture snapshot ([13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams)). The default policy is `(50, 30, AllowWrites: true, AllowCount: false)` and the default caps are `new Capabilities()`.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC2-1 | Happy | The shared `orders` select of 02 (Limit 50, after `(2026-12-01T00:00:00Z, 42)`) | Validate | Success; `QueryIrJson.Write(result) == QueryIrJson.Write(input)` |
| AC2-2 | Happy | Valid insert (2 rows `customer_id,status,total,created_at`), update (`Set status`, `Where id eq 7`), delete (`Where id eq 7`), upsert (row with `id` 7 and the other columns) | Validate each | Each returns success, unchanged |
| AC2-3 | Exceptional | Table `sales.nope`; table `sales.secret_table` (hidden) | Validate a select | `unknown-table` for both |
| AC2-4 | Exceptional | Insert with `policy.AllowWrites=false` on view `open_orders` | Validate | `writes-disabled` (V2 precedes V3) |
| AC2-5 | Exceptional | Insert on `open_orders`; delete on `audit_log`; upsert on `open_orders` | Validate each | `table-read-only`; `table-read-only`; `upsert-not-supported` |
| AC2-5b | Exceptional (Decision Y18) | A test table `legacy_log` with PK `id` and `TransactionalWrites = false` (a MyISAM table); a one-row insert, an update by `id`, a delete by `id` and an upsert on it; a select on it | Validate each | `table-read-only` for the insert, update and delete; `upsert-not-supported` for the upsert; the select succeeds |
| AC2-6 | Exceptional | Select with column `internal_note` (hidden); filter on `nope` | Validate each | `unknown-column` with `Target` = the name |
| AC2-7 | Exceptional | Update `Set` containing `id`; upsert on `order_lines` whose row omits `line_no` (non-identity PK); upsert row with `id` = null; insert with rows naming different columns; insert row containing a computed column added to a test table | Validate each | `validation-failed` for each |
| AC2-7b | Happy (Decision P3) | Insert of 2 rows that supply `id` (identity) with every `Capabilities.IdentityOverride` value; upsert on `orders` with `id` 7 (identity PK); the same on a test table whose PK has `IdentityAlways = true` | Validate each | Success, unchanged; never `upsert-not-supported` |
| AC2-7c | Happy / edge (Decision P4) | Insert of 1 row supplying `id = 0`; upsert on `orders` with `id = 0` | Validate each | Success, unchanged: a supplied `0` is passed to the pack like any other supplied key |
| AC2-7d | Edge / exceptional (Decision P5) | Insert of 1,000 rows; insert of 1,001 rows; the 1,001-row insert with `AllowWrites = false` | Validate each | Success; `write-limit-exceeded` with `Extensions` `limit = 1000` and `affected = 1001`; `writes-disabled` (V2 precedes V15) |
| AC2-7e | Happy (Decision P3 clarification) | Upsert on `orders` whose row omits `id` (single-column identity PK) | Validate | Success, unchanged; story 23.1 renders the Insert form |
| AC2-8 | Exceptional | `Compare(total, Gt, Value("100", String))`; `Like(total, Contains, …)`; `Compare(note_json, Eq, …)` on a Json column added to a test table | Validate each | `type-mismatch` for each |
| AC2-9 | Exceptional | `Compare(status, Eq, Value(null, String))`; `In(status, [Value(null)])` | Validate each | `use-is-null` for each |
| AC2-10 | Edge | `In(status, [])` | Validate | `empty-in-list` |
| AC2-11 | Edge | Filter with exactly 100 nodes; with 101 nodes; `In` with 500 values; with 501 values | Validate each | Success; `query-too-complex`; success; `query-too-complex` |
| AC2-12 | Exceptional | Update with `Where = null`; delete with `Where = null` | Validate each | `unbounded-write` for each |
| AC2-13 | Exceptional / edge | Upsert on `customers_pk` (unique `uq_cust_email`) with `UpsertMatchesAnyUniqueKey=true`; the same with the flag false; upsert on `orders` (no other unique key) with the flag true | Validate each | `upsert-ambiguous-key`; success; success |
| AC2-14 | Edge (INV-5) | Policy `MaxPageSize=200`: Limit 200, Limit 201; Limit 0; `TotalCap = 0` | Validate each | Success; `page-size-exceeded`; `validation-failed`; `validation-failed` |
| AC2-15 | Exceptional | Select with `IncludeTotalCount=true`, `AllowCount=false`; the same with `AllowCount=true` | Validate each | `count-disabled`; success |
| AC2-16 | Exceptional | Select on `audit_log` with `Paging=SinglePage` and an `After`; `After` with 1 value for a 2-column order; select on `documents` with `OrderBy` on `body`; a select without `After` ordered by a String column whose `NativeColumnType.IsLob = true` | Validate each | `cursor-requires-unique-key`; `cursor-invalid`; `cursor-column-type`; `cursor-column-type` |
| AC2-17 | Contract | An IR that breaks V2 and V4 at once (writes disabled, unknown column) | Validate | `writes-disabled` (first in rule order) |
| AC2-18 | Contract (INV-19) | Every failing case above with a value `"s3cret-value"` in the IR | Inspect `GatewayError.Message` and `Target` | Neither contains the value |

## Invariants & Boundaries

- Binding invariants: `INV-2` (snapshot identifiers), `INV-5` (page size), `INV-8` (insert write limit), `INV-10` (bounded writes), `INV-11` (read-only views), `INV-12` (generated identity keys), `INV-13` (supplied identity keys), `INV-19` (no secret exposure)
- Must not change: any file under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: the parameter count and the LIKE pattern length (checked by the base generator, stories 21.4 and 23.1); the cursor signature and binding (story 22.4 cursor codec, called by the translators); the affected-row limit of update, delete and upsert (executor, story 23.2); dialect SQL, endpoints and the console.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E05-REQ-01 Valid IR; INV-12, INV-13 | AC2-1, AC2-2, AC2-7b, AC2-7c, AC2-7e | Valid select, writes and upserts (supplied identity, `0`, omitted identity PK) returned unchanged | Unit |
| E05-REQ-01 Unknown table, Unknown column; INV-2 | AC2-3, AC2-6 | `unknown-table`; `unknown-column` with `Target` | Unit |
| E05-REQ-01 Writes disabled, Rule order | AC2-4, AC2-17 | `writes-disabled` before later rules | Unit |
| E05-REQ-01 Read-only table, Upsert target; INV-11 | AC2-5, AC2-5b | `table-read-only`; `upsert-not-supported` | Unit |
| E05-REQ-01 Write columns, Upsert key | AC2-7 | `validation-failed` for each | Unit |
| E05-REQ-01 Insert write limit, Limit payload; INV-8 | AC2-7d | 1,000 rows pass; 1,001 rows → `write-limit-exceeded` (`limit` 1000, `affected` 1001) | Unit |
| E05-REQ-01 Type mismatch, Null comparison, Empty list, Complexity | AC2-8 … AC2-11 | Exact codes; 100 nodes and 500 values pass | Unit |
| E05-REQ-01 Unbounded write; INV-10 | AC2-12 | `unbounded-write` | Unit |
| E05-REQ-01 Ambiguous upsert | AC2-13 | `upsert-ambiguous-key` only with the flag and another unique key | Unit |
| E05-REQ-01 Page size, Bad limit; INV-5 | AC2-14 | `page-size-exceeded`; `validation-failed` | Unit |
| E05-REQ-01 Count disabled | AC2-15 | `count-disabled` | Unit |
| E05-REQ-01 Cursor column, Single page, Cursor length | AC2-16 | Exact cursor codes | Unit |
| E05-REQ-01 Pure, No values; INV-19 | AC2-18 | No request value in any message or target | Unit |
| E05-REQ-01 Page size; INV-5 (console) | On the Playground GraphQL tab of the analyzed PostgreSQL connection `sales-pg` (mocked Npgsql driver, no database), Dry run on, Run `{ orders(first: 1001) { edges { node { id } } } }` | The errors panel shows `page-size-exceeded` with its message; no SQL preview; the driver spy records zero calls | Console (Playwright), accepted through story 21.8 |

Verify: Run the validator unit tests with no database: an insert of 1,000 rows passes, 1,001 rows returns `write-limit-exceeded`, and each failing rule returns exactly its registry code. Accepted in the console through story 21.8 (Developers preview a GraphQL read's PostgreSQL SQL in the playground): on the GraphQL tab of `sales-pg` with Dry run on, Run `orders(first: 1001)` and see `page-size-exceeded` in the errors panel.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/epic-gw-u5-preview-postgresql-sql.md
- design — [13a validator](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#validator)
- design — [02 validator rules](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#validator-rules), [02 upsert contract](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#upsert-contract-decision-n-2026-12-14)
- design — [01 write limit](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5)
- design — [05 invalidation rules](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules)
- design — [10 error-code registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry)

## Notes

- Decision: 2026-12-14 (Decisions P1 and P6). Takes the validator of former R4 story 1 and the write and upsert guards of old R6 story 1 (now story 23.4) and former R6 story 3.
- Decision: 2026-12-14 (validation finding "second spec"). The V1–V15 rule table moved to [13a validator](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#validator); the former differences with 02 are closed by Decisions Y5 and Y11 (below).
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). V15 compares an insert's row count with the fixed `Limits.MaxWriteRows` (1,000), before any SQL; the affected-row limit of update, delete and upsert is the executor's (story 23.2).
- Decision: 2026-12-14 (Decision P3 clarification, user; AD-28). An upsert that omits a single-column identity PK passes (AC2-7e) and story 23.1 renders the Insert form; an upsert that omits a non-identity PK column stays `validation-failed` (AC2-7).
- Decision: 2026-12-14 (Decision P3, user). A supplied identity value passes for every pack, `0` included (Decision P4: MySQL and MariaDB follow the server's native behaviour); the pack writes the override.
- Decision: 2026-12-14 (source: 10 error-code registry). Writes on views and tables without PK use `table-read-only` (405); `write-not-supported` is not a registry code.
- Decision: 2026-12-14 (source: 02 validator rules and 13 Notes). The parameter count and the LIKE pattern length are generator checks; V14 also rejects LOB order columns with `cursor-column-type`.
- Decision: 2026-12-14 (source: 02 execution, multi-row insert in one statement). All insert rows must name the same columns; otherwise `validation-failed`.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on unit tests with fixture data; no database is involved, so no environment can block it.
- Decision: 2026-12-14 (Decision Z4). Built in U5; its unit and golden tests move it to review, and it is done when the console check of story 21.8 passes. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (Decision Y5, user; Decision Y11, architect; [02 validator rules](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#validator-rules), [13a Notes](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#notes)). The validator returns one error per request: the first failing rule in the V1–V15 order, never a collection of failures (E05-REQ-01 Rule order). 02 and 13a now state the same table, taking the 13a and PRD side.
- Decision: 2026-12-14 (Decision Y6, user). A null inside an `In` list returns `use-is-null` (V7); a Json or Xml column outside `IsNull`, and `Like` on a non-String column, return `type-mismatch` (V6). Closes the former open question on the error behaviour.
- Risk: high — a missed guard lets an unbounded, oversized or hidden-column write reach a customer database through every protocol.
- Extra check: disable each rule in turn in a local build and confirm at least one acceptance case fails for each.
- Decision: 2026-12-14 (Decision Y18, architect R&D; PR review finding 6). V3 also refuses writes to a table whose storage engine cannot roll back (`TableInfo.TransactionalWrites` false; MySQL 8.4 §15.3.1: "Changes to transaction-safe tables are rolled back, but not changes to nontransaction-safe tables"), so the P5 rollback holds for every accepted write (AC2-5b).
