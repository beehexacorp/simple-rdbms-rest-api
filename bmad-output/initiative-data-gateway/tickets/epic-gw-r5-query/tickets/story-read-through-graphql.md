---
id: 2
type: story
title: "Read a table page through /graphql"
parent: "epic-gw-r5-query"
covers: ["REQ-02"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3", "INV-7", "INV-15", "INV-19", "INV-20"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: ["3.3", "3.5", "3.7", "3.8", "5.2"]
refined: true
hitl: false
risk: high
---

# Read a table page through /graphql

## Description

An integrator sends one GraphQL query to `/graphql` and gets a Relay page of one table, or the compiled SQL without touching the database when the request is a dry run. The endpoint shapes what the core pipeline returns; R6 story 1 extends the same endpoint with mutations.

## Requirements

- **REQ-02 — Execute:** WHEN `/graphql` receives one valid root query field without `X-Dry-Run: true`, the gateway shall run it through the core pipeline.
- **REQ-02 — Page shape:** WHEN the core pipeline returns rows, the gateway shall answer 200 with `edges`, `pageInfo` and `extensions.durationMs`.
- **REQ-02 — Real run:** WHILE `X-Dry-Run` is absent, the gateway shall execute without any API-side default, warning or confirmation.
- **REQ-02 — Dry run:** WHEN the request carries `X-Dry-Run: true`, the gateway shall return the dry-run preview delivered by E05 story 2 without any target call.
- **REQ-02 — Header errors:** IF `X-Connection-Id` is missing or unknown, THEN the gateway shall surface the E05 story 2 ProblemDetails (`connection-id-missing` 400, `connection-not-found` 404) before parsing.
- **REQ-02 — Request shape errors:** IF the query has several root fields or a malformed `orderBy` item, THEN the gateway shall answer the core story 3 code with HTTP 400.
- **REQ-02 — Validation errors:** IF the query names an unknown column, THEN the gateway shall answer HTTP 400 with `errors[].extensions.code` `unknown-column`, in dry run and real run alike.
- **REQ-02 — Timeout:** IF a command runs past the 30-second budget, THEN the gateway shall answer `statement-timeout` with the registry status.
- **REQ-02 — Schema drift:** IF the dialect pack classifies a driver error as schema drift, THEN the gateway shall answer 409 `schema-drift`.
- **REQ-02 — Drift condition:** WHEN the gateway answers `schema-drift`, the gateway shall set the connection's `SchemaCurrent` condition to false.
- **REQ-02 — No leak:** IF a driver error message holds a parameter value, THEN the gateway shall keep that value out of the response body and the logs.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-2 (snapshot identifiers), INV-3 (one table, no raw SQL), INV-7 (time and size bounds), INV-15 (dry run), INV-19 (no secret exposure), INV-20 (one error registry).
- Must not change: the core translators, validator, generator and executor (call them, do not fork them); the dry-run and header handling of E05 story 2.
- Out of scope: cursor paging rules (story 3); mutations (R6 story 1); each dialect's read SQL (the Read SQL story of each dialect pack).

## Verification

Fixture: the core fake dialect pack and its scripted driver (core story 8), the analyzed fixture connection and the [03 example query](../../../../arch-data-gateway/detail-design/03-graphql.md#request--response-examples).

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-02 Execute, Page shape | 03 example query; mocked driver returns the fixture rows | 200 Relay connection with the fixture rows, `pageInfo`, `extensions.durationMs`; SQL equals the fake-pack golden | API test (mocked driver) |
| REQ-02 Dry run, INV-15 | Same query with `X-Dry-Run: true` | SQL and parameter names and types returned; driver spy records zero opens and zero commands | API test (driver spy) |
| REQ-02 Real run | Same query without `X-Dry-Run` | Executed once; no warning field in the response | API test |
| REQ-02 Header errors | No `X-Connection-Id`; unknown id | 400 `connection-id-missing`; 404 `connection-not-found` (ProblemDetails, end-to-end check of E05 story 2) | API test |
| REQ-02 Request shape errors, INV-3 | Two root fields; `orderBy: [{created_at: DESC, id: ASC}]` | 400 `one-root-field-only`; 400 `orderby-invalid` (end-to-end check of core story 3); zero driver calls | API test |
| REQ-02 Validation errors, INV-2 | Unknown column, once dry run and once real | HTTP 400 `unknown-column` both times | API test |
| REQ-02 Timeout, INV-7 | Mocked command that exceeds 30 s (fake clock) | `statement-timeout` | API test (mocked driver) |
| REQ-02 Schema drift, Drift condition | The fake pack classifies a mocked driver error as schema drift | 409 `schema-drift`; the connection's `SchemaCurrent` is false | API test |
| REQ-02 No leak, INV-19 | Mocked driver error whose message holds the bound value `s3cret-value` | Neither the body nor the captured logs hold `s3cret-value` or SQL text | API test (log capture) |
| INV-1 | Statement log of the example query | Values appear only as parameters | Contract test |
| INV-20 | Every error case above | Each code and status matches the [registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry) | Contract test |

Verify: Run the 03 example query through the core fake dialect pack and a mocked driver: the Relay connection carries the fixture rows; with `X-Dry-Run: true` the SQL comes back and the target sees no call; a two-root-field query returns `one-root-field-only`.

## References

- parent — [epic-gw-r5-query](../epic-gw-r5-query.md), section Requirements
- design — [03-graphql.md](../../../../arch-data-gateway/detail-design/03-graphql.md#request--response-examples), sections Request / response examples, Dry run, Error mapping
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md)
- design — [05-cursor-pagination.md](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md)
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground), section Playground (the console caller)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry
- story — [E05 story 2: Generate GraphQL SDL and OData CSDL and wire the endpoints](../../epic-gw-r4-schema-and-monitoring/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) (context resolver, headers, dry run)
- story — [core story 3](../../epic-gw-core-pipeline/tickets/story-translate-graphql-to-queryir.md), [core story 5](../../epic-gw-core-pipeline/tickets/story-generate-read-sql.md), [core story 7](../../epic-gw-core-pipeline/tickets/story-execute-compiled-commands.md), [core story 8](../../epic-gw-core-pipeline/tickets/story-run-pipeline-end-to-end-with-fake-pack.md)
- story — [R6 story 1: Create, update, delete and upsert rows through /graphql](../../epic-gw-r6-mutations/tickets/story-graphql-create-update-delete.md) (extends this endpoint)

## Notes

- Decision: 2026-12-14 (Decisions N3, O3, P1). Former S3 story 3. The endpoint is dialect-neutral and accepted on the core fake dialect pack; translation, validation, SQL generation and execution are core stories 2, 3, 5 and 7; the Firebird console acceptance is an epic `Done when` check on [Read SQL for Firebird](../../epic-gw-dialect-firebird/tickets/story-read-sql-firebird.md), not a prerequisite.
- Decision: 2026-12-14 (source: validation report, R5 ownership row). The dry run and the header errors are delivered by E05 story 2, and `one-root-field-only` and `orderby-invalid` by core story 3; this story keeps their rows as end-to-end checks.
- Decision: 2026-12-14 (product owner). Cross-epic `after`: core 3.3 (GraphQL translator), 3.5 (read SQL), 3.7 (executor), 3.8 (fake pack harness) and E05 5.2 (endpoint wiring, dry run).
- Risk: high — a wrong read endpoint returns wrong rows or leaks values to every integrator and agent that reads through it.
- Extra check: a reviewer replays the 03 example in dry run and compares the returned SQL and parameter types with the fake-pack golden by hand.
