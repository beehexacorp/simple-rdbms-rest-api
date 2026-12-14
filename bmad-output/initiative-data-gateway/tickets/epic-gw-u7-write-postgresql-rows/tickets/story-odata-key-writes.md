---
id: 5
type: story
title: "Write rows by key through /odata (POST, PATCH, PUT, DELETE)"
parent: epic-gw-u7-write-postgresql-rows
covers: ["E07-REQ-07"]
okrs: []
invariants: ["INV-7", "INV-9", "INV-11", "INV-12", "INV-13", "INV-14", "INV-15", "INV-19", "INV-20"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md"]
after: [1, 2, 3, "21.3", "21.5", "22.5"]
refined: true
hitl: false
risk: medium
---

# Write rows by key through /odata (POST, PATCH, PUT, DELETE)

## Description

An integrator creates, updates, upserts and deletes single PostgreSQL rows by key through `/odata`, or previews any of them with a dry run, and gets standard OData statuses, `Location` headers and entities. The story extends the story 22.5 `/odata` endpoint; the core pipeline does the guards, SQL and transaction.

## Requirements

- **E07-REQ-07 — Create:** WHEN `POST /odata/{set}` with a JSON object body succeeds, the gateway shall answer 201 with `Location` and the created entity.
- **E07-REQ-07 — Create minimal:** WHEN a successful POST carries `Prefer: return=minimal`, the gateway shall answer 204 with `Location`, `OData-EntityId` and `Preference-Applied`.
- **E07-REQ-07 — Generated key:** WHEN a POST body omits an identity key, the gateway shall name the generated key in `Location` without a second query.
- **E07-REQ-07 — Supplied key:** WHEN a POST body supplies an identity key, the gateway shall store and return the supplied value.
- **E07-REQ-07 — Update:** WHEN `PATCH /odata/{set}({key})` updates one row, the gateway shall answer 204.
- **E07-REQ-07 — Update representation:** WHEN a successful PATCH carries `Prefer: return=representation`, the gateway shall answer 200 with the entity and `Preference-Applied`.
- **E07-REQ-07 — Upsert:** WHEN `PUT /odata/{set}({key})` succeeds, the gateway shall answer 201 with `Location` and the inserted or replaced entity.
- **E07-REQ-07 — Upsert minimal:** WHEN a successful PUT carries `Prefer: return=minimal`, the gateway shall answer 204 with `Location`, `OData-EntityId` and `Preference-Applied`.
- **E07-REQ-07 — Upsert status:** The gateway shall choose the PUT status without regard to the affected-row count the driver reports.
- **E07-REQ-07 — No insert detection:** The gateway shall run no key-existence read for a PUT without a conditional header.
- **E07-REQ-07 — Replace:** WHEN a PUT body omits a writable column, the gateway shall set that column to null.
- **E07-REQ-07 — Upsert new key:** WHEN a PUT names an identity key that does not exist, the gateway shall insert the row with the URL key value.
- **E07-REQ-07 — Delete:** WHEN `DELETE /odata/{set}({key})` removes one row, the gateway shall answer 204 with no body.
- **E07-REQ-07 — Key not found:** IF a PATCH or DELETE affects 0 rows, THEN the gateway shall answer 404 `key-not-found` with the key segment as `target`.
- **E07-REQ-07 — Location form:** The gateway shall write the key in `Location` and `OData-EntityId` in the URL literal form of [04](../../../../arch-data-gateway/detail-design/04-odata.md#write-endpoint-contract-r6).
- **E07-REQ-07 — Precondition timing:** The gateway shall evaluate `If-Match`, then `If-None-Match`, after the normal checks and before the write statement runs.
- **E07-REQ-07 — Errors first:** IF a request fails a normal check, THEN the gateway shall answer that error, 404 included, whatever its conditional headers.
- **E07-REQ-07 — If-Match star:** WHEN a PATCH or DELETE carries `If-Match: *`, the gateway shall process the request as without the header.
- **E07-REQ-07 — If-Match entity tag:** IF a request carries `If-Match` with entity tags and the target exists, THEN the gateway shall answer 412 `precondition-failed` with no write.
- **E07-REQ-07 — If-None-Match star:** IF a POST, PATCH, PUT or DELETE carries `If-None-Match: *` and the target exists, THEN the gateway shall answer 412 `precondition-failed` and run no write statement.
- **E07-REQ-07 — If-None-Match entity tag:** WHEN a request carries `If-None-Match` with entity tags only, the gateway shall process the request as without the header.
- **E07-REQ-07 — Update-only PUT:** WHEN a PUT carries `If-Match: *`, the gateway shall send an update by key.
- **E07-REQ-07 — Update-only miss:** IF a PUT with `If-Match: *` affects 0 rows, THEN the gateway shall answer 412 `precondition-failed`.
- **E07-REQ-07 — Insert-only PUT:** WHEN a PUT carries `If-None-Match: *` and no row has the key, the gateway shall insert the row and answer 201 with `Location`.
- **E07-REQ-07 — Invalid precondition:** IF an `If-Match` or `If-None-Match` header mixes `*` with entity tags, THEN the gateway shall answer 400 `validation-failed` with no driver call.
- **E07-REQ-07 — No create idempotency:** The gateway shall process every POST as a new create and ignore an `Idempotency-Key` header.
- **E07-REQ-07 — Body type:** IF the body is not `application/json` or not a JSON object, THEN the gateway shall answer 400 `validation-failed`.
- **E07-REQ-07 — Unknown property:** IF the body holds an unknown property, THEN the gateway shall answer 400 `unknown-column`.
- **E07-REQ-07 — Key mismatch:** IF a PUT body key differs from the URL key, THEN the gateway shall answer 400 `validation-failed`.
- **E07-REQ-07 — Read-only target:** IF a write targets a view or a table without a primary key, THEN the gateway shall refuse it with `table-read-only` or `upsert-not-supported`.
- **E07-REQ-07 — Error body:** IF a guard, the generator, the executor or the connection fails, THEN the gateway shall answer the OData error body with the registry status.
- **E07-REQ-07 — Timeout:** IF a write runs past the 30-second budget, THEN the gateway shall roll back and answer 504 `statement-timeout`.
- **E07-REQ-07 — Affected-row limit:** IF a PATCH, PUT or DELETE affects more than 1,000 rows, THEN the gateway shall roll back and answer 400 `write-limit-exceeded`.
- **E07-REQ-07 — Limit annotations:** The `write-limit-exceeded` error object shall carry the instance annotations `@beehexa.limit` and `@beehexa.affected`.
- **E07-REQ-07 — Refused key:** IF the database refuses a supplied identity key, THEN the gateway shall roll back and answer 403 `identity-override-denied`.
- **E07-REQ-07 — Schema drift:** WHEN the gateway answers `schema-drift`, the gateway shall set the connection's `SchemaCurrent` condition to false.
- **E07-REQ-07 — No leak:** IF a write fails, THEN the gateway shall return and log no SQL text, parameter value or driver message.
- **E07-REQ-07 — Dry run:** WHEN a POST, PATCH, PUT or DELETE carries `X-Dry-Run: true`, the gateway shall return every statement with parameter names and types and make no target call.
- **E07-REQ-07 — Dry-run guards:** WHILE a write carries `X-Dry-Run: true`, the gateway shall apply the same write guards.
- **E07-REQ-07 — Dry-run preconditions:** WHILE a write carries `X-Dry-Run: true`, the gateway shall not evaluate its conditional headers.
- **E07-REQ-07 — Dry-run statement form:** WHEN a dry-run PUT carries `If-Match: *` or `If-None-Match: *`, the gateway shall preview the update or insert that the header selects.
- **E07-REQ-07 — Dry-run warning:** WHEN a dry run carries a conditional header, the gateway shall add the warning "preconditions are evaluated only on execution".
- **E07-REQ-07 — Equivalence:** The gateway shall compile each method into the same command as the equivalent GraphQL mutation of story 23.4.

## Invariants & Boundaries

- Binding invariants: INV-7 (time and size bounds), INV-9 (affected-row write limit), INV-11 (read-only views), INV-12 (generated identity keys), INV-13 (supplied identity keys), INV-14 (refused key override), INV-15 (dry run), INV-19 (no secret exposure), INV-20 (one error registry).
- Must not change: the core pipeline contracts (call them, do not fork them); the `/odata` read behavior, value forms and error body of story 22.5.
- Out of scope: update or delete by filter on OData (AD-9); ETags and row versions (no response carries an `ETag` or `@odata.etag`); create idempotency keys (Decision Y4); `$batch`; deep insert; each dialect's DML and error numbers (PostgreSQL story 23.3, Firebird story 25.4); the server behavior for a supplied `0` key on MySQL and MariaDB (roadmap packs, Decision Z3); the playground (story 23.6).

## Verification

Fixture: API tests with the analyzed fixture connection `sales-pg` (dialect `postgresql`, server PostgreSQL 19.0, the core fixture snapshot, writes allowed), the PostgreSQL pack (stories 21.7 and 23.3) and the core scripted ADO.NET doubles of story 19.2 as the mocked Npgsql driver, with its event log. Rows marked *seam* run a stubbed pack member or part list, because no release-1 pack shows that behavior; they are unit-test seams, not acceptance (Decision Z4). No database is involved.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC2-1 | Happy | Main scripted with 1 returned row, `id = 43` | `POST /odata/orders` body `{"customer_id":7,"status":"open","total":55.5,"created_at":"2026-12-14T09:00:00Z"}` | 201; `Location: http://localhost/odata/orders(43)`; body has `@odata.context` `…#orders/$entity` and the 6 visible columns; command equals PostgreSQL golden W1 (story 23.3); one `Commit` |
| AC2-2 | Edge | Main scripted with 1 returned row holding only `id = 43` | AC2-1 with `Prefer: return=minimal` | 204, no body; `Location` and `OData-EntityId` equal `…/orders(43)`; `Preference-Applied: return=minimal`; the command returns the `id` column only |
| AC2-3 | Happy | Update scripted `NonQuery(1)`; then 1 returned row | `PATCH /odata/orders(7)` body `{"status":"closed"}`; again with `Prefer: return=representation` | 204; then 200 with the entity and `Preference-Applied: return=representation`; the second command equals PostgreSQL golden W3 |
| AC2-4 | Happy (Decision Y12) | Upsert scripted with 1 row and `recordsAffected 1`; then 2; then 0 | `PUT /odata/orders(7)` with the story 21.3 AC4-5 body (no `shipped_at`), each; then once with `Prefer: return=minimal` | 201 with `Location: http://localhost/odata/orders(7)` and the entity all three times; the event log holds the upsert only (no existence read); command equals PostgreSQL golden W5 (`shipped_at` bound as null) and the `upsertOrders` command of story 23.4 AC1-3; with `return=minimal` 204, no body, `Location` and `OData-EntityId` `…/orders(7)` and `Preference-Applied: return=minimal` |
| AC2-5 | Happy | Delete scripted `NonQuery(1)` | `DELETE /odata/orders(7)` | 204; Main only (no read-before, no returning clause) |
| AC2-6 | Exceptional | PATCH and DELETE scripted `NonQuery(0)` | `PATCH /odata/orders(9999)`; `DELETE /odata/orders(9999)` | 404 `{error:{code:"key-not-found", target:"orders(9999)"}}` for both |
| AC2-7 | Edge | Composite-key insert returning `order_id=1, line_no=2`; `customers_pk` insert returning key `O'Brien` | `POST /odata/order_lines`; `POST /odata/customers_pk` | `Location` ends `order_lines(order_id=1,line_no=2)`; `Location` ends `customers_pk('O%27%27Brien')` |
| AC2-8 | Exceptional (Decision Y2) | Key-existence read scripted with 1 row; then with 0 rows | `PATCH /odata/orders(7)` with `If-Match: W/"1"` body `{"status":"closed"}`, each | 412 `precondition-failed`: the event log holds the existence read only, no write statement and no `Commit`; then 404 `key-not-found` (the 404 wins over the precondition) |
| AC2-19 | Happy (Decisions Y2, Y12) | Update scripted with 1 returned row; then `NonQuery(0)` | `PUT /odata/orders(7)` with `If-Match: *` and the AC2-4 body, each | 201 with `Location` ending `orders(7)` and the entity, and the command is an update by key (not the W5 upsert); then 412 `precondition-failed` with one `Rollback` |
| AC2-20 | Happy (Decision Y2) | Key-existence read scripted with 0 rows, insert returning `id = 500`; then the existence read with 1 row | `PUT /odata/orders(500)` with `If-None-Match: *` and the AC2-4 body, each | 201 with `Location` ending `orders(500)` and the entity, the command an insert with `id` 500 bound; then 412 `precondition-failed` with no write statement |
| AC2-21 | Edge (Decision Y2) | `DELETE` scripted `NonQuery(1)`; `PATCH` scripted `NonQuery(1)` | `DELETE /odata/orders(7)` with `If-Match: *`; `PATCH /odata/orders(7)` with `If-None-Match: "x"`; `POST /odata/orders` with `If-None-Match: *`; `PATCH /odata/orders(7)` with `If-Match: *, "a"` | 204; 204 (header without effect); 412 `precondition-failed` with zero driver calls (the entity set exists); 400 `validation-failed` with zero driver calls |
| AC2-22 | Edge (Decision Y2) | — | `PATCH /odata/orders(7)` with `If-Match: "a"` and `X-Dry-Run: true`; `PUT /odata/orders(7)` with `If-None-Match: *` and `X-Dry-Run: true` | 200 `@beehexa.dryRun: true` with the warning "preconditions are evaluated only on execution", zero driver calls; the PUT preview shows an `insert` |
| AC2-23 | Contract (Decision Y4) | Insert scripted twice with `id = 43`, then `id = 44` | `POST /odata/orders` with the AC2-1 body and `Idempotency-Key: k1`, sent twice | Two inserts in the event log, 201 with `orders(43)` then `orders(44)`; no key stored; the header has no effect |
| AC2-9 | Exceptional | — | `PATCH /odata/open_orders(1)`; `PUT /odata/audit_log(1)`; policy forbids writes with `POST /odata/orders` (with and without `X-Dry-Run: true`) | 405 `table-read-only`; 400 `upsert-not-supported`; 403 `writes-disabled` both times; OData error bodies, zero driver calls |
| AC2-10 | Exceptional | — | `POST /odata/orders` with `Content-Type: text/plain`; body `[1]`; body `{"nope":1}`; `PUT /odata/orders(7)` body with `"id":8` | 400 `validation-failed`; 400 `validation-failed`; 400 `unknown-column`; 400 `validation-failed` |
| AC2-11 | Exceptional | Main throws `PostgresException` `23505` with message `dup key 's3cret-value'`; another `23514`; another blocked past 30 s on the fake clock | `POST /odata/orders` each | 409 `unique-violation`; 400 `check-violation`; 504 `statement-timeout`; one `Rollback` each; no `s3cret-value`, SQL or driver text in body or logs |
| AC2-12 | Happy | — | `POST /odata/orders` (AC2-1 body), `PATCH /odata/orders(7)` body `{"status":"closed"}`, `PUT /odata/orders(7)` and `DELETE /odata/orders(7)`, each with `X-Dry-Run: true` | 200 `@beehexa.dryRun: true` each: `insert` and `upsert` with one `Main` holding `RETURNING` (PostgreSQL W1 and W5); `update` and `delete` with one `Main` and no `RETURNING`; parameter names and types only; zero driver calls |
| AC2-13 | Exceptional (*seam* for the first) | The PostgreSQL pack registered with `Parts = Connect \| Analyze \| Read` (the state before story 23.3); a connection with unreadable credentials | `POST /odata/orders` each | 501 `dialect-write-not-available`; 409 `credentials-unreadable` |
| AC2-14 | Happy (Decision P3) | Main scripted with 1 returned row, `id = 9` | `POST /odata/orders` with the AC2-1 body plus `"id":9` | 201; `Location` ends `orders(9)`; entity `id = 9`; command equals PostgreSQL golden W11 (`id` bound as a parameter, no `OVERRIDING`); AC2-1 (no `id`) stays the generated-key case |
| AC2-15 | Happy (Decisions P3, Y12) | Upsert scripted with 1 returned row, `id = 500` (the key did not exist) | `PUT /odata/orders(500)` with the story 21.3 AC4-5 body | 201 with `Location` ending `orders(500)` and the entity with `id = 500`; `id` 500 from the URL bound in the upsert values; never `upsert-not-supported` |
| AC2-16 | Exceptional (Decision P3, *seam*) | Main throws an error that a stubbed `Errors.MapExecution` returns as `identity-override-denied` (no release-1 pack raises it) | AC2-14 request; AC2-15 request | 403 `{error:{code:"identity-override-denied"}}` both times; one `Rollback`, no `Commit`; no driver message in body or logs |
| AC2-17 | Exceptional / edge (Decisions P5, Y3) | PATCH scripted `NonQuery(1001)` (a key the database does not enforce as unique); then `NonQuery(1000)` | `PATCH /odata/orders(7)` body `{"status":"closed"}` twice | 400 `{"error":{"code":"write-limit-exceeded","target":null,"message":…,"@beehexa.limit":1000,"@beehexa.affected":1001}}` with no `innererror`, one `Rollback`, no `Commit`; then 204 with one `Commit` |
| AC2-18 | Edge | Main scripted to throw `PostgresException` `42703` (mapped to `schema-drift` by story 23.3) | `PATCH /odata/orders(7)` | 409 `schema-drift`; the connection's `SchemaCurrent` is false; rollback |

| Requirement / invariant | Cases | Check Method |
| --- | --- | --- |
| E07-REQ-07 Create, Create minimal, Update, Update representation, Upsert, Upsert minimal, Upsert status, No insert detection, Replace, Delete, Location form, Equivalence | AC2-1 … AC2-5, AC2-7, AC2-15 | API test (scripted driver) |
| E07-REQ-07 Generated key, Supplied key, Upsert new key; INV-12, INV-13 | AC2-1, AC2-2, AC2-14, AC2-15 | API test (scripted driver) |
| E07-REQ-07 Refused key; INV-14 | AC2-16 | API test |
| E07-REQ-07 Key not found, Precondition timing, Errors first, If-Match star, If-Match entity tag, If-None-Match star, If-None-Match entity tag, Update-only PUT, Update-only miss, Insert-only PUT, Invalid precondition, Dry-run preconditions, Dry-run statement form, Dry-run warning | AC2-6, AC2-8, AC2-19 … AC2-22 | API test (scripted driver) |
| E07-REQ-07 No create idempotency | AC2-23 | API test (scripted driver) |
| E07-REQ-07 Body type, Unknown property, Key mismatch, Read-only target, Error body, Dry-run guards; INV-11, INV-20 | AC2-9, AC2-10, AC2-13 | API test |
| E07-REQ-07 Timeout, No leak; INV-7, INV-19 | AC2-11 | API test (log capture) |
| E07-REQ-07 Affected-row limit, Limit annotations; INV-9 | AC2-17 | API test (scripted driver, error body snapshot) |
| E07-REQ-07 Schema drift | AC2-18 | API test |
| E07-REQ-07 Dry run; INV-15 | AC2-12 | API test (driver spy) |
| E07-REQ-07 in the console | Playground OData tab on `sales-pg` (mocked Npgsql driver), Dry run off: `PATCH orders(7)` body `{"status":"closed"}` with Main scripted `NonQuery(1)`; `PUT orders(9)` with `If-None-Match: *` (existence read empty, insert returning `id = 9`); `PATCH orders(7)` with Main scripted `NonQuery(1001)` → Status 204; then 201 with `Location` ending `orders(9)` and the entity; then the errors panel shows `write-limit-exceeded` with limit 1000 and affected 1001 | Console (Playwright), accepted through story 23.6 |

Verify: Through the PostgreSQL pack and the mocked Npgsql driver, POST returns 201 with `Location`, PATCH 204, PUT 201 with `Location` and the entity whether it inserted or replaced, and DELETE 204 on `/odata/orders`, with commands equal to the GraphQL mutation goldens; each method with `X-Dry-Run: true` makes zero target calls; a PATCH scripted to affect 1,001 rows returns 400 `write-limit-exceeded` with `@beehexa.limit` and `@beehexa.affected` after a rollback; a missing key returns 404 `key-not-found`; an entity-tag `If-Match` returns 412 with no write, and PUT with `If-None-Match: *` inserts with 201. Accepted in the console through story 23.6 (Run mutations and OData writes from the playground): on `sales-pg` with Dry run off, `PATCH orders(7)` shows 204, `PUT orders(9)` with `If-None-Match: *` shows 201 with its `Location`, and a PATCH scripted to affect 1,001 rows shows `write-limit-exceeded` with limit 1000 and affected 1001.

## References

- parent — [epic-gw-u7-write-postgresql-rows](../epic-gw-u7-write-postgresql-rows.md), section Requirements
- design — [04-odata.md](../../../../arch-data-gateway/detail-design/04-odata.md#write-endpoint-contract-r6), sections Endpoints, Example, Conditional requests, Idempotency of creates, Write endpoint contract (R6), Errors
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), section Write limit and policy limits (Decision P5)
- design — [03-graphql.md](../../../../arch-data-gateway/detail-design/03-graphql.md#upsert-r6-decision-n-2026-12-14), section Upsert (R6)
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#notes), section Notes
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry
- story — [story 22.5: Read and page through OData](../../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-read-through-odata.md) (the endpoint, value forms and error body this story extends)
- story — [story 21.3](../../epic-gw-u5-preview-postgresql-sql/tickets/story-translate-odata-to-queryir.md), [story 23.1](story-generate-write-sql.md), [story 23.2](story-execute-writes-in-the-commandexecutor.md), [story 23.3](story-write-sql-postgresql.md), [story 23.4](story-graphql-create-update-delete.md) (GraphQL twins), [story 21.5](../../epic-gw-u5-preview-postgresql-sql/tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md) (pipeline); [story 23.6](story-run-mutations-and-odata-writes-from-the-playground.md) (console acceptance)
- roadmap — [Connect to MySQL](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-connect-mysql.md), [Connect to MariaDB](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-connect-mariadb.md) (found-rows setting); [Write SQL and errors for MySQL](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-write-sql-mysql.md), [Write SQL and errors for MariaDB](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-write-sql-mariadb.md) (supplied `0` key; roadmap packs, Decision Z3)
- standard — [OData Protocol 4.01](https://docs.oasis-open.org/odata/odata/v4.01/odata-v4.01-part1-protocol.html), §8.2.4, §8.2.5, §8.2.8.7, §8.3.3, §8.3.4, §9.1.2, §9.1.4, §11.4.2, §11.4.3, §11.4.4 (accessed 2026-12-14)
- standard — [RFC 9110 HTTP Semantics](https://www.rfc-editor.org/rfc/rfc9110.html), §9.2.2, §9.3.4, §13.1.1, §13.1.2, §13.2.1, §13.2.2, §15.3.2 (accessed 2026-12-14)

## Notes

- Decision: 2026-12-14 (Decisions N3, P1). Former S6 story 2, narrowed to the `/odata` write endpoint; it took `PUT` by key (upsert) from former story 3. URL and key mapping are story 21.3, guards story 21.1, DML story 23.1; the error body is the story 22.5 writer.
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). A PATCH, PUT or DELETE that affects more than 1,000 rows is rolled back and answered 400 `write-limit-exceeded` (AC2-17); a POST holds one entity, so the insert limit never refuses it.
- Decision: 2026-12-14 (Decision P3, user). An identity key is generated when omitted and stored as given when supplied, in the POST body or the PUT URL (AC2-1, AC2-14, AC2-15); a refused override answers 403 `identity-override-denied` (AC2-16).
- Decision: 2026-12-14 (Decision Y12, user: "put/post là 201 để thể hiện là đã làm gì đó"; supersedes the PUT part of the P1 consolidation and the PUT 200 cells of Decision Y2; [04 Write endpoint contract](../../../../arch-data-gateway/detail-design/04-odata.md#write-endpoint-contract-r6)). Every successful PUT answers 201 with `Location` and the entity, whether it inserted or replaced, as POST does; `Prefer: return=minimal` keeps 204 with `Location` and `OData-EntityId` (OData 4.01 Part 1 §8.2.8.7, §8.3.4). No key-existence read or insert detection is added (AC2-4, AC2-15, AC2-19). RFC 9110 §9.3.4 requires 201 on create; 201 on a replace departs from RFC 9110 §9.3.4 and OData §11.4.3 (200 or 204) by user choice.
- Decision: 2026-12-14 (source: 04, section Endpoints and Notes; OData Protocol 4.01 §8.3.3). POST with `return=minimal` selects the PK columns only (story 21.3), so `Location` and `OData-EntityId` name a generated key without a second query (AC2-2).
- Decision: 2026-12-14 (Decision Y2, architect R&D; [04 Conditional requests](../../../../arch-data-gateway/detail-design/04-odata.md#conditional-requests-if-match-and-if-none-match); OData 4.01 Part 1 §8.2.4, §8.2.5, §11.4.4; RFC 9110 §13.1.1, §13.1.2, §13.2.1, §13.2.2). There are no ETags in v1, so 428 never occurs and the headers are evaluated as a service without ETags: an entity-tag `If-Match` is always false (412), `If-None-Match: *` on an existing target is false (412; 304 on GET), an entity-tag `If-None-Match` has no effect, PUT with `If-Match: *` only updates and PUT with `If-None-Match: *` only inserts (201). Preconditions come after the normal checks, so a missing key still answers 404. Only PATCH and DELETE with an entity-tag `If-Match` or `If-None-Match: *`, and PUT with `If-None-Match: *`, run a key-existence read, through the read pipeline and outside the write transaction (AC2-8, AC2-19 … AC2-22). Closes the former open question on `If-None-Match` and `If-Match: *`.
- Decision: 2026-12-14 (source: 04, section Example). `key-not-found` follows the affected-row count, so the MySQL and MariaDB packs must report found rows (`UseAffectedRows=false`) for an unchanged PATCH; this handoff belongs in [Connect to MySQL](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-connect-mysql.md) and [Connect to MariaDB](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-connect-mariadb.md), roadmap packs (Decision Z3). PostgreSQL reports the rows the statement matched, so no release-1 setting is needed.
- Decision: 2026-12-14 (Decision P5 item 2, implementing P4 item 3). A supplied `0` key is pack behavior, specified and tested in the MySQL and MariaDB Write SQL stories (roadmap packs, Decision Z3); this endpoint states no requirement for it.
- Decision: 2026-12-14 (source: core epic Notes and story 23.1). The 2026-12-12 gaps are closed: `RETURNING` belongs to the dialect packs (SQL Server `OUTPUT` returns with the roadmap SQL Server pack); `schema-drift` on writes is AC2-18; idempotency is settled by Decision Y4.
- Decision: 2026-12-14 (product owner). `after`: story 23.1 (write SQL), 23.2 (transaction and write limit), 23.3 (PostgreSQL write forms and errors), 21.3 (OData translator), 21.5 (pipeline) and 22.5 (the `/odata` endpoint this story extends).
- Decision: 2026-12-14 (Decision Y4, architect R&D; [04 Idempotency of creates](../../../../arch-data-gateway/detail-design/04-odata.md#idempotency-of-creates); RFC 9110 §9.2.2; OData 4.01 Part 1 §11.4.2; draft-ietf-httpapi-idempotency-key-header-09 §2.5.1). Create idempotency is not supported in this phase: POST is not idempotent, the gateway ignores `Idempotency-Key` and stores no keys, and clients read by key before retrying a create (AC2-23). Closes validation report S7.
- Decision: 2026-12-14 (Decision Y3, architect R&D; [04 Errors](../../../../arch-data-gateway/detail-design/04-odata.md#errors); OData JSON Format 4.01 §21.1, §22). The OData `write-limit-exceeded` error carries `limit` and `affected` as the instance annotations `@beehexa.limit` and `@beehexa.affected` of the error object; `innererror` stays omitted in production (AC2-17).
- Risk: medium — a wrong status or `Location` breaks OData clients' writes, but the core validator and executor enforce the same guards underneath.
- Decision: 2026-12-14 (Decision Z4, spine [Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) U7). Old E07 story 2 now runs on the PostgreSQL pack with a mocked Npgsql driver instead of the core fake dialect pack; AC2-13 (no Write part) and AC2-16 (refused override) stay on seams because no release-1 pack shows those behaviors. Built in U7; its API tests move it to review, and it is done when the console check of story 23.6 passes. The fake pack stays a unit-test seam.
