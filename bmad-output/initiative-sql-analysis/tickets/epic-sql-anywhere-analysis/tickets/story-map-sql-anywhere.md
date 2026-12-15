---
id: 2
type: "story"
title: "Map SQL Anywhere facts and CRUD profile"
parent: "epic-sql-anywhere-analysis"
covers: ["REQ-04", "REQ-07"]
invariants: ["INV-1", "INV-2", "INV-4"]
context: ["simple-rdbms-rest-api/dialect-parser/sql-anywhere-profile-v1.md", "simple-rdbms-rest-api/dialect-parser/sql-anywhere-17-oracle.json", "simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/dialect-parser/sql-anywhere-semantic-gates-v1.md", "simple-rdbms-rest-api/dialect-parser/crud-security-profile.md"]
after: [1, "1.2"]
refined: true
hitl: false
risk: "high"
---

# Map SQL Anywhere facts and CRUD profile

## Description

The package's `IIrMapper` maps parser output into the shared IR, with literal sites by grammar role and function calls as facts, the package supplies its `IDialectRules`, and Core's CRUD profile v2 evaluator decides (Decision Z7). ~~Map parser output into the shared Core report … and evaluate it with the shared CRUD profile v2 evaluator.~~ (superseded wording)

## Requirements

- **REQ-04 — Coverage and facts:** WHEN analysis completes, the adapter shall report scope, effects, WHERE presence, literal sites, function calls, markers, pagination and coverage gaps in the shared report.
- WHEN a `TOP` or `START AT` operand is an unsigned integer literal, the adapter shall report the role `row_limit_count` or `row_offset_count`.
- WHEN a statement calls a function, the adapter shall report the call name and span as a fact.
- WHEN a direct read has `FOR UPDATE BY LOCK`, the adapter shall report a lock effect fact.
- **REQ-05 — Function allowlist (retired 2026-12-14, Decision Z6c):** ~~WHEN a call names a SQL Anywhere 17 built-in, the adapter shall classify it through the versioned non-writing function allowlist.~~
- **REQ-06 — Unknown function (retired 2026-12-14, Decision Z6c):** ~~IF a called function is absent from the allowlist, THEN the adapter shall report unknown effect coverage.~~
- **REQ-07 — Shared policy:** WHEN the shared Core evaluator reads the report, it shall apply CRUD profile v2 per statement and per batch with stable reason codes.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-2` (withhold unresolved authorization), `INV-4` (request isolation)
- Must not change: Core's contracts and evaluator from epic-sql-analysis-framework stories 1 and 2 (~~epic-postgresql-analysis stories 1 and 3~~, superseded by Decision Z7).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-04 | Four CRUD actions with fixture context | Exact regions, effects, ordered markers, pagination | Public gates `Story=2` |
| REQ-04 | Oracle `top-start-at` and the other TOP/START AT cases | `inlineValueCount` 0 and `roleAllowedLiteralCount` as in the oracle; no inline-value finding (SA-A01) | Oracle test |
| REQ-04 | `UPPER(note)` and a user function in a read | Function-call facts; decision unchanged (Decision Z6c) | Golden test |
| REQ-04 | Oracle `for-update-by-lock` | Lock effect fact; `allow_candidate` with bound marker (SA-A05) | Oracle test |
| REQ-07 | Oracle two complete SELECTs; unparsed tail | `allow_candidate`; `indeterminate` (SA-A06) | Public gates |
| REQ-07 | Oracle `quoted-identifier-off`; `ansinull` Off | `unsupported`; `complete` with no effect on the decision | Public gates |
| REQ-07 | Inline literal outside the role allowlist, unfiltered write, missing binding | Reject or indeterminate with shared reason codes | Public gates |

Verify: `dotnet test tests/Beehexa.SqlSecure.SqlAnywhere.Tests --filter Story=2` passes all public acceptance gates.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-sql-anywhere-analysis/epic-sql-anywhere-analysis.md, section Requirements
- gates — simple-rdbms-rest-api/dialect-parser/sql-anywhere-semantic-gates-v1.md
- prerequisite — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-sql-analysis-framework/tickets/story-analyze-through-registry.md, story-evaluate-crud-profile-in-core.md (since Decision Z7; formerly epic-postgresql-analysis stories 1 and 3)

## Notes

- Decision: 2026-12-14 (Decision N1). SQL Anywhere is in the plan; this offline story proceeds from the SAP SQL Anywhere 17 SQL reference and needs no engine.
- High risk: a misclassified literal role hides an inline value. Extra check: review each TOP and START AT role mapping against the SAP 17 row-limitation page.
- Decision: 2026-12-14 (user, Decision Z6c). REQ-05 and REQ-06 are retired; the allowlisted, unknown and writing function goldens and the allowlist review are removed.
- Decision: 2026-12-14 (user, Decision Z6b). A string or number literal passed as a function argument stays `SQLS_INLINE_VALUE`; no function-argument role exists.
- ~~Waits on epic-postgresql-analysis stories 1 and 3 because: shared report contract and strict evaluator.~~ Superseded by Decision Z7 (2026-12-15): waits on epic-sql-analysis-framework story 2 (Core's evaluator); the SQL Anywhere `IDialectRules` supply ODBC `?` markers, statement heads, the `TOP`/`START AT` roles and the pinned settings. Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: [1, "1.2"]` (framework story 2).
