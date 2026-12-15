---
id: 3
type: story
title: "PostgreSQL requests execute exactly the analyzed positional text"
parent: "epic-rest-api-adoption"
covers: ["REQ-11", "REQ-12", "REQ-13"]
okrs: []
invariants: ["INV-1", "INV-3"]
context: ["simple-rdbms-rest-api/bmad-output/architecture-v1.md", "simple-rdbms-rest-api/dialect-parser/crud-security-profile.md", "simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md", "simple-rdbms-rest-api/dialect-parser/compiler-design.md"]
after: ["2.1", "2.6", "1.1"]
refined: false
hitl: false
risk: high
---

# PostgreSQL requests execute exactly the analyzed positional text

## Description

A PostgreSQL SQL query request with `@name` placeholders is rewritten once to positional `$n` text by the PostgreSQL package's `IPlaceholderRewriter` (epic-postgresql-analysis story 6; Decision Z7), which the REST API obtains through `IDialectRegistry` and calls; the REST API owns no rewriter. Exactly that text runs through `NpgsqlBatch`, one command per statement span. The gate in story 1 analyzes this same text, so the analyzed text equals the executed text (Decision Z6i). If the package reports that the rewriter's statement boundaries differ from libpg_query's statement spans, the request is rejected without execution.

## Requirements

- **REQ-11 — Placeholder rewrite:** WHEN a PostgreSQL request holds `@name` placeholders, the REST API shall obtain the `$n` text from the PostgreSQL package's `IPlaceholderRewriter`.
- WHEN the REST API calls the rewriter, it shall pass the request text and the dictionary key names, never the values.
- IF the rewriter returns a failure, such as two keys that differ only in case, THEN the REST API shall reject the request without execution.
- IF the package reports rewriter boundaries that differ from parser statement spans, THEN the REST API shall reject the request without execution.
- WHEN a dictionary entry matches no placeholder, the REST API shall leave it unbound and unsent.
- WHEN the REST API logs an unused dictionary entry, the REST API shall log its name only.
- **REQ-12 — Unknown placeholder:** IF an `@name` has no dictionary entry, THEN the REST API shall reject the request with `SQLS_UNBOUND_PARAMETER` without execution.
- **REQ-13 — Exact execution:** WHEN a PostgreSQL request executes, the REST API shall send one `NpgsqlBatchCommand` per analyzed statement span, using the exact byte slice of the rewritten text.
- WHEN the REST API builds a batch command, the REST API shall add unnamed `NpgsqlParameter` values in `$k` order.
- WHEN the REST API reports a rejection, it shall map rewritten spans to original spans with the rewriter's span map.

## Invariants & Boundaries

- Binding invariants: `INV-1` (exact text), `INV-3` (no values in logs)
- Must not change: the success response shape of `POST /api/sql/{connectionId}/query`; SQL Server, MySQL, Oracle and SAP SQL Anywhere request paths; the PostgreSQL package's rewriter (owned by epic-postgresql-analysis story 6).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-11 | `SELECT id FROM t WHERE id = @id LIMIT 10` with `{"id": 1}` | Rewritten text `SELECT id FROM t WHERE id = $1 LIMIT 10`; one batch command; one unnamed parameter | Unit test + driver spy |
| REQ-11 | `UPDATE t SET title = @title WHERE id = @id; SELECT id, title FROM t WHERE id = @id` | `$1`, `$2` in statement 1 and `$1` in statement 2; two batch commands in order | Unit test + driver spy |
| REQ-11 | Dictionary `{"Id": 1, "id": 2}` (rewriter failure) | HTTP 400; driver spy records no command | Negative test |
| REQ-11 | Test double package whose boundary check reports a disagreement | HTTP 400; driver spy records no command | Negative test |
| REQ-11 | Rewriter spy on any request with parameter `"secret-value"` | The rewriter receives names only; no value | Unit test |
| REQ-11 | Dictionary with an extra unused key `"secret"` | Not bound, not sent; log holds the name only | Unit test + log assertion |
| REQ-11 | `WHERE id = :id` | The rewriter leaves it unchanged; PostgreSQL syntax rejects it in story 1's analysis; no execution | Unit test |
| REQ-12 | `WHERE id = @missing` | HTTP 400 with `SQLS_UNBOUND_PARAMETER`; driver spy records no command | Negative test |
| REQ-13, INV-1 | Every golden of this story and of story 1 | Driver spy: each executed byte equals the analyzed byte at the same position; each statement runs once, in order; no other SQL | Unit test + driver spy |
| REQ-13 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test): `BEGIN; UPDATE ...; COMMIT` as three `NpgsqlBatchCommand`s on a PostgreSQL database; every resource the test created is removed afterwards and the removal is reported | One explicit transaction; the update is committed once | Real-DB test (opt-in) |

Verify: With a mocked Npgsql driver, the parameterized SELECT and the two-statement batch return rows and the driver spy shows the exact rewritten text and positional parameters; `@missing` returns HTTP 400 and the spy records no command.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-rest-api-adoption/epic-rest-api-adoption.md, section Requirements
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md, section PostgreSQL named-placeholder rewrite (Decision Z6i)
- rewriter — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-postgresql-analysis/tickets/story-rewrite-postgresql-placeholders.md (owner of the rewrite rules since Decision Z7)
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, section Placeholders and rewriters
- policy — simple-rdbms-rest-api/dialect-parser/crud-security-profile.md, section Analyzed text and binding (Z6i, Z6j)
- profile — simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md, Binding provider (per-statement ordinals)

## Notes

- Decision: 2026-12-14 (Sofia's call, recorded for review). The rewrite and execution path is a separate story because adding it to story 1 would double that story (about 20 requirements). It has its own failure modes (tokens, numbering, byte-exact batch execution) testable with a driver spy, and story 1's gate analyzes its output, so this story comes first in build order.
- Decision: 2026-12-14 (refinement state). New story written by the product owner from Decision Z6i; `refined: false` until the user approves Requirements and Verification.
- Decision: 2026-12-14 (architect R&D, not user-stated). An unused dictionary entry is allowed and not sent; `:name` is not a placeholder in the gated endpoint.
- Open question: Does the response for a batch equal what the legacy Dapper path returned for the same SQL (rows of the first result set)? Check with a mocked driver first.
- Open question: Does any consumer send `:name` placeholders today? Those consumers would switch to `@name`.
- ~~Waits on epic-postgresql-analysis story 1 because: the rewrite uses the PostgreSQL scanner tokens and statement spans from that adapter.~~ Superseded by Decision Z7 (2026-12-15): waits on epic-postgresql-analysis stories 1 and 6 (front end, own lexer, rewriter and boundary check) and epic-sql-analysis-framework story 1 (`IDialectRegistry`). Standalone boards cannot declare cross-epic `after`; verify before starting. Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: ["2.1", "2.6", "1.1"]`.
- Decision: 2026-12-15 (user, Decision Z7; product owner ticket pass). This story calls the PostgreSQL package's `IPlaceholderRewriter` and owns no rewriter. The token rules moved to epic-postgresql-analysis story 6 and are tested there, not repeated here: ~~WHEN an operator token exactly `@` is directly followed by an identifier or keyword token, the REST API shall treat the pair as a placeholder. The REST API shall not rewrite `@` inside a string, dollar-quoted string, quoted identifier or comment, nor `@@`, `@>` or `<@`. WHEN the REST API matches a placeholder name, the REST API shall compare it with dictionary keys case-insensitively. IF the dictionary holds two keys that differ only in case, THEN the REST API shall reject the request without execution. WHEN the REST API numbers placeholders, it shall number distinct names per statement by first occurrence and reuse a repeated name's number. WHEN a request holds `:name`, the REST API shall leave it unchanged.~~ Former verification row moved there: ~~`@id` inside `'...'`, `$$...$$`, `"..."` and a comment; `a @> b`; `@@x` → text unchanged.~~ The duplicate-key rejection and the `:name` behavior stay observable here through the rewriter's result.
