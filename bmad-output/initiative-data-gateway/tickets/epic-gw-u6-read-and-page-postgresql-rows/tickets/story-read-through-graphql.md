---
id: 3
type: story
title: "Read a table page through /graphql"
parent: epic-gw-u6-read-and-page-postgresql-rows
covers: ["E06-REQ-03", "E06-REQ-04"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3", "INV-4", "INV-7", "INV-19", "INV-20"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md"]
after: [1, 2, "21.2", "21.5", "21.6"]
refined: true
hitl: false
risk: high
---

# Read a table page through /graphql

## Description

An integrator sends one GraphQL query to `/graphql` without a dry run and gets a Relay page of one PostgreSQL table, run end to end through the core pipeline. The endpoint shapes what the pipeline returns; story 23.4 extends the same endpoint with mutations, and the dry run stays with story 21.6.

## Requirements

- **E06-REQ-03 — Execute:** WHEN `/graphql` receives one valid root query field without `X-Dry-Run: true`, the gateway shall run it through the core pipeline.
- **E06-REQ-03 — Page shape:** WHEN the core pipeline returns rows, the gateway shall answer 200 with `edges`, `pageInfo` and `extensions.durationMs`.
- **E06-REQ-03 — Real run:** WHILE `X-Dry-Run` is absent, the gateway shall execute without any API-side default, warning or confirmation.
- **E06-REQ-03 — Request shape errors:** IF a real-run query has several root fields or a malformed `orderBy` item, THEN the gateway shall answer the story 21.2 code with HTTP 400.
- **E06-REQ-03 — Validation errors:** IF a real-run query names an unknown column, THEN the gateway shall answer HTTP 400 with `errors[].extensions.code` `unknown-column` and no driver call.
- **E06-REQ-03 — Timeout:** IF a command runs past the 30-second budget, THEN the gateway shall answer `statement-timeout` with the registry status.
- **E06-REQ-03 — Schema drift:** IF the dialect pack classifies a driver error as schema drift, THEN the gateway shall answer 409 `schema-drift`.
- **E06-REQ-03 — Drift condition:** WHEN the gateway answers `schema-drift`, the gateway shall set the connection's `SchemaCurrent` condition to false.
- **E06-REQ-03 — No leak:** IF a driver error message holds a parameter value, THEN the gateway shall keep that value out of the response body and the logs.
- **E06-REQ-04 — End to end:** WHEN the 03 or 04 example read runs through the pipeline with the PostgreSQL pack, the pipeline shall return rows and `HasMore`.
- **E06-REQ-04 — Same command:** WHEN equivalent GraphQL and OData reads execute, the pipeline shall send byte-identical PostgreSQL commands to the driver.
- **E06-REQ-04 — Same seek:** WHEN GraphQL `after` and OData `$skiptoken` carry the same cursor, the pipeline shall execute byte-identical seek commands.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-2 (snapshot identifiers), INV-3 (one table, no raw SQL), INV-4 (deterministic SQL), INV-7 (time and size bounds), INV-19 (no secret exposure), INV-20 (one error registry).
- Must not change: the core translators, validator, generator, pipeline and executor (call them, do not fork them); the dry run, the header errors and the endpoint wiring of story 21.6.
- Out of scope: the dry run and the header errors `connection-id-missing` and `connection-not-found` (story 21.6); cursor paging rules (story 22.4); mutations (story 23.4); the PostgreSQL read SQL (story 21.7) and Firebird's (story 25.3).

## Verification

Fixture: API tests with the analyzed fixture connection `sales-pg` (dialect `postgresql`, server PostgreSQL 19.0, the core fixture snapshot), the PostgreSQL pack, the core scripted ADO.NET doubles of story 19.2 as the mocked Npgsql driver, the core `FakeCursorCodec` for `"tok-42"` (the signed codec is story 22.4), and the [03 example query](../../../../arch-data-gateway/detail-design/03-graphql.md#request--response-examples). No database is involved.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E06-REQ-03 Execute, Page shape | 03 example query; mocked driver returns the fixture rows | 200 Relay connection with the fixture rows, `pageInfo`, `extensions.durationMs`; the executed SQL equals PostgreSQL golden R2 of story 21.7 | API test (mocked driver) |
| E06-REQ-03 Real run | Same query without `X-Dry-Run` | Executed once; no warning field in the response | API test |
| E06-REQ-03 Request shape errors, INV-3 | Two root fields; `orderBy: [{created_at: DESC, id: ASC}]` | 400 `one-root-field-only`; 400 `orderby-invalid` (end-to-end check of story 21.2); zero driver calls | API test |
| E06-REQ-03 Validation errors, INV-2 | Unknown column, real run | HTTP 400 `unknown-column`; zero driver calls | API test |
| E06-REQ-03 Timeout, INV-7 | Mocked command that exceeds 30 s (fake clock) | `statement-timeout` (504) | API test (mocked driver) |
| E06-REQ-03 Schema drift, Drift condition | The PostgreSQL pack's error mapper stubbed to return `schema-drift` for a mocked driver error (the SQLSTATE map arrives in story 23.3) | 409 `schema-drift`; the connection's `SchemaCurrent` is false | API test |
| E06-REQ-03 No leak, INV-19 | Mocked driver error whose message holds the bound value `s3cret-value` | Neither the body nor the captured logs hold `s3cret-value` or SQL text | API test (log capture) |
| E06-REQ-04 End to end (E2E-1) | The 03 read example (story 21.2 AC3-1 request) through `QueryPipeline.RunAsync` with the PostgreSQL pack; the mocked driver scripted with 3 rows for the R2 SQL | `Read` outcome; command equal to golden P1 (= R2); 2 rows; `HasMore = true` | Integration (mocked driver) |
| E06-REQ-04 Same command (E2E-2) | The 04 example (story 21.3 AC4-1 request), same script | `CompiledCommandJson` byte-identical to E2E-1; same rows and `HasMore` | Integration (mocked driver) |
| E06-REQ-04 Same seek (E2E-3) | GraphQL `after: "tok-42"` and OData `$skiptoken=tok-42`, each executed | Byte-identical commands equal to golden P3; the driver receives `@p3, @p4` = `(2026-12-01T00:00:00Z, 42)` | Integration (mocked driver) |
| INV-1 | Statement log of the example query | Values appear only as parameters | Contract test |
| INV-20 | Every error case above | Each code and status matches the [registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry) | Contract test |
| E06-REQ-03, E06-REQ-04 in the console | Playground GraphQL tab on `sales-pg` (mocked Npgsql driver scripted with the fixture rows), Dry run off: **Run** the 03 example query; then **Run** a query naming `totl` | The results table shows the fixture rows with **Next page** enabled; then the errors panel shows `unknown-column` and its line | Console (Playwright), accepted through story 22.6 |

Verify: Run the 03 example query and its 04 twin through the PostgreSQL pack and the mocked Npgsql driver: the Relay connection carries the fixture rows, both protocols execute the byte-identical golden R2 command, and a two-root-field query returns `one-root-field-only` with no driver call. Accepted in the console through story 22.6 (Developers run reads and page rows in the playground): on `sales-pg` with Dry run off, **Run** of the 03 example fills the results table, and a query naming `totl` shows `unknown-column`.

## References

- parent — [epic-gw-u6-read-and-page-postgresql-rows](../epic-gw-u6-read-and-page-postgresql-rows.md), section Requirements
- design — [03-graphql.md](../../../../arch-data-gateway/detail-design/03-graphql.md#request--response-examples), sections Request / response examples, Error mapping
- design — [13a pipeline steps](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#pipeline-steps); [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md)
- design — [05-cursor-pagination.md](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md)
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground), section Playground (the console caller)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry
- design — [PostgreSQL design](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#golden-file-layout-and-test-doubles), section Testing
- story — [story 21.6: Developers read the generated GraphQL SDL and OData $metadata](../../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) (context resolver, headers, dry run)
- story — [story 21.2](../../epic-gw-u5-preview-postgresql-sql/tickets/story-translate-graphql-to-queryir.md), [story 21.4](../../epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md), [story 21.5](../../epic-gw-u5-preview-postgresql-sql/tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md), [story 21.7](../../epic-gw-u5-preview-postgresql-sql/tickets/story-read-sql-postgresql.md), [story 22.1](story-execute-reads-in-the-commandexecutor.md), [story 22.2](story-execute-postgresql-reads-with-the-mocked-driver.md)
- story — [story 23.4: Create, update, delete and upsert rows through /graphql](../../epic-gw-u7-write-postgresql-rows/tickets/story-graphql-create-update-delete.md) (extends this endpoint)

## Notes

- Decision: 2026-12-14 (Decisions N3, O3, P1). Former S3 story 3. The endpoint is dialect-neutral; translation, validation, SQL generation and execution are stories 21.2, 21.1, 21.4 and 22.1.
- Decision: 2026-12-14 (Decision Z4, spine [Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) U6). Old E06 story 2 now runs on the PostgreSQL pack with a mocked Npgsql driver instead of the core fake dialect pack, and absorbs the end-to-end read part of old E03 story 8 (E06-REQ-04, cases E2E-1 … E2E-3 from the old AC8-1, AC8-2 and AC8-4); the golden harness and the dry-run pipeline of old E03 story 8 are story 21.5. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (Decision Z4). Built in U6; its API and integration tests move it to review, and it is done when the console check of story 22.6 passes.
- Decision: 2026-12-14 (source: validation report, R5 ownership row; brief for this replan). The dry run and the header errors are delivered and tested by story 21.6, so their requirement lines and rows were removed here as duplicates; `one-root-field-only` and `orderby-invalid` are story 21.2 codes, kept here as real-run end-to-end checks. INV-15 left this story with the dry run.
- Decision: 2026-12-14 (source: [PostgreSQL design, Errors](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#errors)). PostgreSQL maps `42P01`, `42703` and `42804` to `schema-drift` only from story 23.3; the drift rows here stub the pack's error mapper, which tests the endpoint rule and not the SQLSTATE map.
- Decision: 2026-12-14 (product owner). `after`: story 22.1 (executor reads), 22.2 (PostgreSQL execution), 21.2 (GraphQL translator), 21.5 (pipeline) and 21.6 (endpoint wiring, dry run).
- Assumption: E2E-3 uses the core `FakeCursorCodec`, which decodes `"tok-42"`, because the signed codec of story 22.4 comes after this story.
- Risk: high — a wrong read endpoint returns wrong rows or leaks values to every integrator that reads through it.
- Extra check: a reviewer replays the 03 example for real and compares the executed SQL and parameter types with PostgreSQL golden R2 by hand.
