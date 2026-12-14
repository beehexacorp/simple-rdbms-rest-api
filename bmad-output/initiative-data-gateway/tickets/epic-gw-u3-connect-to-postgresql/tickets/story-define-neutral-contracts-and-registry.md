---
id: 1
type: story
title: "Define the neutral pipeline contracts, QueryIR and the dialect registry"
parent: epic-gw-u3-connect-to-postgresql
covers: ["E03-REQ-01"]
okrs: []
invariants: ["INV-2", "INV-19", "INV-20"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/09-structure-fsd-ddd.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: ["17.1"]
refined: true
hitl: false
risk: high
---

# Define the neutral pipeline contracts, QueryIR and the dialect registry

## Description

Every later core part and both release-1 dialect packs, PostgreSQL first and Firebird second, build against one dialect-neutral model, one dialect pack contract and one dialect registry. The story ships no dialect SQL, no native type mapping and no driver; it is built in U3 and accepted in the console through story 19.4.

## Requirements

- **E03-REQ-01 — QueryIR:** The core shall define `QueryIR` and its filter, order and value records as written in [13a QueryIR](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#queryir).
- **E03-REQ-01 — Snapshot model:** The core shall define the snapshot and raw catalog types as written in [13a schema read model](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#schema-read-model-and-catalog-types).
- **E03-REQ-01 — Service contracts:** The core shall define the four neutral service contracts as written in [13a neutral service contracts](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#neutral-service-contracts).
- **E03-REQ-01 — Pack contract:** The core shall define `IDialectPack` and its five members as written in [13a dialect pack contract](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#dialect-pack-contract).
- **E03-REQ-01 — Pack defaults:** WHEN a pack does not override an optional member, the core shall apply the default listed in 13a.
- **E03-REQ-01 — Registry:** WHEN the pipeline asks for a dialect id and an operation the pack has shipped, the registry shall return that pack.
- **E03-REQ-01 — Unknown dialect:** IF no pack with the `Connect` part is registered for the dialect id, THEN the registry shall return `dialect-not-supported` (400).
- **E03-REQ-01 — Release-1 dialects:** The core shall list exactly `postgresql` and `firebird`, in that order, in `DialectId.Scheduled` (Decision Z3).
- **E03-REQ-01 — No read part:** IF the registered pack lacks the `Read` part, THEN the registry shall return `dialect-read-not-available` (501).
- **E03-REQ-01 — No write part:** IF the registered pack lacks the `Write` part, THEN the registry shall return `dialect-write-not-available` (501).
- **E03-REQ-01 — Duplicate pack:** IF two packs share one dialect id, THEN the registry shall throw `InvalidOperationException` naming the id at construction.
- **E03-REQ-01 — Version variant:** WHEN a pack serves several server versions, `SyntaxFor(ServerInfo)` shall return the syntax of the reported version.
- **E03-REQ-01 — Naming:** WHEN a translator or the snapshot builder needs entity names, `EntityNaming.Build` shall return one `EntityNameMap` that follows the 13a naming rules.
- **E03-REQ-01 — Reserved names:** IF a table or column name would begin with `__`, or would equal a generated GraphQL type name, another entity name or a filter combinator, THEN `EntityNaming.Build` shall escape it and resolve the collision under the 13a naming rules (Decision Y15).
- **E03-REQ-01 — Hidden names:** IF a table is hidden or a column is hidden or unsupported, THEN `EntityNaming.Build` shall give it no name.
- **E03-REQ-01 — Keyset order:** WHEN a translator asks for a page order, `KeysetOrderResolver` shall return the final order and paging mode under 05 rules 1–6.
- **E03-REQ-01 — Empty unique key:** WHEN `KeysetOrderResolver` chooses a tie-breaker, it shall skip a unique key that has no columns.
- **E03-REQ-01 — Order column type:** IF an order column is Binary, Json, Xml or a LOB, THEN `KeysetOrderResolver` shall return `cursor-column-type`.
- **E03-REQ-01 — Values:** WHEN a protocol value targets a column, `ScalarValues.Convert` shall return the canonical CLR value of that column's `ScalarType`.
- **E03-REQ-01 — Bad value:** IF a protocol value cannot convert to the column's `ScalarType`, THEN `ScalarValues.Convert` shall return `type-mismatch`.
- **E03-REQ-01 — Normalize filter:** WHEN a translator builds a filter, `FilterNormalizer` shall flatten nested `And` and `Or` nodes and keep the item order.
- **E03-REQ-01 — Canonical JSON:** The core shall write QueryIR and CompiledCommand JSON in the canonical form of [13a canonical JSON](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#canonical-json-and-hashes).
- **E03-REQ-01 — Hashes:** The core shall compute `FilterHash` and `StatementHash` exactly as 13a defines them.
- **E03-REQ-01 — Scope matcher:** The core shall provide `SchemaScopeMatcher.Includes` as the only scope matcher for analyze, every pack and the drift job.
- **E03-REQ-01 — Fingerprint fold:** The core shall provide `CatalogFingerprint.Fold` as the only schema fingerprint fold for every pack.
- **E03-REQ-01 — Write limit:** The core shall define the fixed write limit `Limits.MaxWriteRows` as 1,000 rows (Decision P5).
- **E03-REQ-01 — Policy bounds:** IF a connection policy gets a page size outside 1–1,000 or a timeout outside 1–30 s, THEN its constructor shall throw.
- **E03-REQ-01 — Error registry:** The core shall map every `ErrorCodes` constant to its HTTP status in the 10 error-code registry.
- **E03-REQ-01 — No secrets:** The core records shall never print a parameter value, a `Value` or a connection secret through `ToString()`.
- **E03-REQ-01 — Dependencies:** The architecture test shall fail when `Beehexa.Rdbms.Core` references a driver, GraphQL-Parser or `Microsoft.OData` package.
- **E03-REQ-01 — Test seams:** The core shall provide the fixture snapshot and `GoldenAssert` of [13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams).

## Owned contracts

The contracts that this story builds are written out in [13a — Core pipeline contracts](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md), sections Errors, results and limits; Schema read model and catalog types; QueryIR; Entity naming; Keyset order, values, cursor port and translation context; Neutral service contracts; Dialect pack contract; Dialect registry; Canonical JSON and hashes; Architecture rules. 13 owns them; this story builds them.

## Acceptance criteria

The verification contract: each row names its input and the exact expected output. Inputs use the fixture snapshot of 13a.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC1-1 | Happy | A registry with test packs (unit seams) for the ids in `DialectId.Scheduled`, each with `Connect, Read, Write` | Read `DialectId.Scheduled`; `Resolve(id, Read)` for each of its ids | `[postgresql, firebird]` in that order; the pack with that id is returned for each |
| AC1-2 | Exceptional | The same registry | `Resolve(id, Connect)` for `sqlanywhere`, `mysql`, `mariadb`, `sqlserver` and `oracle`; `Resolve("db2", Read)` | Each fails with `dialect-not-supported` (HTTP 400): the reserved roadmap ids resolve like an unknown id |
| AC1-3 | Exceptional | A test `firebird` pack with `Parts = Connect \| Analyze` | `Resolve(firebird, Read)`; `Resolve(firebird, Write)` | `dialect-read-not-available` (501); `dialect-write-not-available` (501) |
| AC1-4 | Contract | Two fake packs with the same id | `new DialectRegistry(packs)` | `InvalidOperationException` naming the id |
| AC1-5 | Happy | A test pack (unit seam, id `fake`) with two syntax variants keyed on `ServerInfo.Version.Major` | `SyntaxFor(ServerInfo("1.4", 1.4, {}))` and `SyntaxFor(ServerInfo("2.0", 2.0, {}))` | The version-1 syntax instance; the version-2 syntax instance |
| AC1-6 | Happy (INV-2) | The fixture snapshot ([13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams)) | `EntityNaming.Build` | `sales.orders` (default schema) → `orders`, suffix `Orders`. `sales.order_lines` → `order_lines`, `OrderLines`. `archive.Order Lines` → `archive_order_lines`. `2024data` → `t_2024data`. `archive.orders` and a second table `archive.ORDERS` → `archive_orders` and `archive_orders_2`. The hidden table and the hidden column are absent |
| AC1-6b | Edge (Decision Y15) | A test snapshot in the default schema: table `orders` with columns `id`, `__row_id` and `or`; table `orders_edge`; table `__tmp` | `EntityNaming.Build` | `orders` fields `id`, `t___row_id`, `or_2`; `orders_edge` → `orders_edge_2` (`orders` owns the type `orders_edge`); `__tmp` → `t___tmp`; no name begins with `__` |
| AC1-7 | Happy | Table `orders` (PK `id`) | `Resolve(orders, [created_at DESC], false)` | Order `created_at DESC NULLS FIRST, id ASC NULLS LAST`, mode `Keyset` |
| AC1-8 | Edge | Table `customers` (no PK, unique key `uq_email(email)` NOT NULL); view `open_orders` | `Resolve(customers, [], false)`; `Resolve(open_orders, [id], true)`; `Resolve(open_orders, [], false)` | `email ASC`, `Keyset`; `id ASC`, `DeclaredKeyset`; empty order, `SinglePage` |
| AC1-9 | Exceptional | Tables `documents` and `orders`; a test table `notes` (PK `id`) with `memo` String whose `NativeColumnType.IsLob = true` | `Resolve(documents, [body], false)`; `Resolve(orders, [nope], false)`; `Resolve(notes, [memo], false)` | `cursor-column-type`; `unknown-column`; `cursor-column-type` |
| AC1-9b | Edge | Table `customers` given an extra unique key `uq_expr` with no columns (functional index) listed before `uq_email` | `Resolve(customers, [], false)` | `email ASC`, `Keyset`: the empty key is skipped |
| AC1-10 | Happy / edge | Columns of each `ScalarType` | `ScalarValues.Convert` with `"100"` (Decimal), `42L` (Int64), `"2026-12-01T00:00:00Z"` (DateTime), `"2026-12-01T00:00:00Z"` (DateTimeOffset), `"2026-12-01"` (Date), `null` (nullable String) | `100m`; `42L`; `DateTime(2026,12,1,0,0,0, Unspecified)`; `DateTimeOffset(…, +00:00)`; `DateOnly(2026,12,1)`; `Value(null, String)` |
| AC1-11 | Exceptional | The same columns | `Convert("abc", Int64)`; `Convert(70000L, Int16)`; `Convert("2026-12-01T00:00:00+07:00", DateTime)` | `type-mismatch` for each |
| AC1-12 | Contract | The shared `orders` QueryIR built in code | `QueryIrJson.Write` twice, and once more after rebuilding the IR with new list instances | Three byte-identical strings, equal to `goldens/core/queryir/orders-shared.json` |
| AC1-13 | Contract | Two IRs that differ only in `Limit` | `QueryIrJson.FilterHash` | Equal hashes; an IR with `total gt 101` gives a different hash |
| AC1-14 | Contract | `FilterNormalizer.Normalize(And[And[a,b], Or[c]])` | Normalize | `And[a,b,c]`: the nested And is flattened, the single-item Or is unwrapped and the order is kept |
| AC1-15 | Contract (INV-19) | `SqlParameterValue("$p0", "s3cret", String, varchar(20))`, `Value("s3cret", String)`, `ParsedConnectionString("…Password=s3cret", "…Password=***")` | `ToString()` and string interpolation of each | No output contains `s3cret` |
| AC1-16 | Contract | — | `new ConnectionPolicy(1001, 30, true, false)`; `new ConnectionPolicy(50, 31, true, false)`; `(50, 0, …)` | `ArgumentOutOfRangeException` for each |
| AC1-16b | Contract (Decision P5) | — | Read `Limits.MaxWriteRows`; list the members of `ConnectionPolicy` | `1000`; `ConnectionPolicy` has `MaxPageSize`, `TimeoutSeconds`, `AllowWrites` and `AllowCount` and no write-cap member |
| AC1-17 | Contract (INV-20) | `ErrorCodes` | `HttpStatus` for every constant | Equals the registry status of 10: `dialect-read-not-available` 501, `dialect-write-not-available` 501, `table-read-only` 405, `writes-disabled` 403, `identity-override-denied` 403, `statement-timeout` 504, `database-error` 502, `schema-drift` 409, `cursor-stale-schema` 409, `unique-violation` 409, `foreign-key-violation` 409, `unknown-entity` 404, `key-not-found` 404, `write-limit-exceeded` 400, `connect-timeout` 422, `connect-driver-error` 422, `introspection-permission-denied` null (run error), and 400 for every other listed code (`not-null-violation` and `check-violation` included) |
| AC1-18 | Contract | A fake pack that implements only the members without defaults | Compile, then call `Types.Bind`, `Types.Read`, `Types.Supports`, `Types.PrepareCommand`, `Errors.MapExecution`, `Errors.MapOther`, `Errors.SqlStateOf`, `Connections.ClearPool`, `Connections.Complete`, `Schema.HealthCheckSql`, and on `SyntaxFor(...)`: `ParameterStyle`, `LikeEscape`, `CountExpression`, `StartsWith`, `ProjectColumn`; a `RawTable` and a `TableInfo` built without `TransactionalWrites` | The defaults apply: `DbType` from `ToDbType`; DBNull is read as null; `Supports` true; `PrepareCommand` and `ClearPool` change nothing; `Complete` returns the same `ParsedConnectionString`; `MapExecution` and `MapOther` return null; `SqlStateOf` returns `DbException.SqlState`; `SELECT 1`; `Named`; `('\\', "ESCAPE '\\'", "\\%_")`; `COUNT(*)`; null; the quoted name unchanged; `TransactionalWrites` true (Decision Y18) |
| AC1-20 | Happy / edge | `SchemaScope(["sales.*", "dbo.AR_*", "audit_log"], ["*.tmp_*"], IncludeViews: false)` | `SchemaScopeMatcher.Includes` for `sales.orders` (Table), `SALES.Orders` (Table), `sales.tmp_x` (Table), `sales.open_orders` (View), `dbo.AR_INV` (Table), `dbo.ap_inv` (Table), `archive.audit_log` (Table), `""."audit_log"` (Firebird, no schema); then the same tables with `SchemaScope([], [])` | `true`, `true`, `false` (exclude wins), `false` (views off), `true`, `false`, `true`, `true`; with the empty scope every table and view is `true` |
| AC1-21 | Contract | Rows `["a1", "b2"]`; the same rows reversed; zero rows | `CatalogFingerprint.Fold` each, twice | `"sha256:" + hex(SHA-256("a1\nb2"))`, stable across calls; the reversed order gives a different value; zero rows give `"sha256:" + hex(SHA-256(""))`. `RowHash("x")` is the 64-character lower-case hex SHA-256 of `"x"` |
| AC1-19 | Contract | The architecture test | Run it over `Beehexa.Rdbms.Core` | No dependency on `FirebirdSql.*`, `Npgsql*`, `MySqlConnector*`, `Microsoft.Data.SqlClient*`, `Sap.Data.*`, `Oracle.*`, `GraphQLParser*` or `Microsoft.OData.*`. Stories 21.2 and 21.3 (translators) and each dialect pack add their assembly to the same test |

## Invariants & Boundaries

- Binding invariants: `INV-2` (snapshot identifiers), `INV-19` (no secret exposure), `INV-20` (one error registry)
- Must not change: any file under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Must not change: the registry codes and statuses of [10](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry); this story adds no code.
- Out of scope: dialect SQL, catalog SQL, type names and error numbers (the PostgreSQL pack stories 19.4, 20.2, 21.7 and 23.3; the Firebird pack in U9); snapshot building and storage (story 20.1); the cursor codec (story 22.4); endpoints and the console (story 19.3 onward); the roadmap dialect packs (Decision Z3).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E03-REQ-01 Registry, Release-1 dialects, Unknown dialect, No read part, No write part | AC1-1, AC1-2, AC1-3 | `postgresql` and `firebird` resolve; the five roadmap or set-aside ids and `db2` give `dialect-not-supported`; `dialect-read-not-available`; `dialect-write-not-available` | Unit |
| E03-REQ-01 Duplicate pack, Version variant | AC1-4, AC1-5 | Construction fails naming the id; the version syntax is chosen | Unit |
| E03-REQ-01 Naming, Reserved names, Hidden names; INV-2 | AC1-6, AC1-6b | Entity names as listed; reserved and colliding names escaped; hidden table and column absent | Unit |
| E03-REQ-01 Keyset order, Empty unique key, Order column type | AC1-7, AC1-8, AC1-9, AC1-9b | Order and paging mode as listed; `cursor-column-type`; empty key skipped | Unit |
| E03-REQ-01 Values, Bad value | AC1-10, AC1-11 | Canonical CLR values; `type-mismatch` | Unit |
| E03-REQ-01 Canonical JSON, Hashes, Normalize filter, Test seams | AC1-12, AC1-13, AC1-14 | Byte-identical golden JSON; hash rules; normalized filter | Unit + golden |
| INV-19; E03-REQ-01 No secrets | AC1-15 | No secret in any `ToString()` | Unit |
| E03-REQ-01 Policy bounds, Write limit | AC1-16, AC1-16b | Out-of-range policy rejected; `Limits.MaxWriteRows` = 1000; no write-cap policy member | Unit |
| INV-20; E03-REQ-01 Error registry | AC1-17 | Every status equals the registry | Unit |
| E03-REQ-01 QueryIR, Snapshot model, Service contracts, Pack contract, Pack defaults | AC1-18 | A fake pack with only the required members compiles and gets every default | Unit |
| E03-REQ-01 Dependencies | AC1-19 | No forbidden reference | Architecture test |
| E03-REQ-01 Scope matcher, Fingerprint fold | AC1-20, AC1-21 | One scope matcher and one fold with the listed results | Unit |
| E03-REQ-01 Registry, Pack contract (console) | In the Connect sheet, pick PostgreSQL and press **Connect** against the mocked Npgsql driver answering `19.0` | Step 1 shows ✅ `Done` with version 19.0 and the PostgreSQL capabilities: the registry resolved `postgresql` to its pack through these contracts | Console (Playwright), accepted through story 19.4 |

Verify: Run the core unit tests with no database: `postgresql` and `firebird` resolve, `sqlanywhere`, `mysql`, `mariadb`, `sqlserver` and `oracle` return `dialect-not-supported`, the read and write not-available codes appear, `Limits.MaxWriteRows` is 1000 and the architecture test passes. Accepted in the console through story 19.4 (Developers test a PostgreSQL connection string from the Connect sheet): pick PostgreSQL in the Connect sheet, press **Connect** against the mocked Npgsql driver, and see step 1 ✅ `Done` with version 19.0 and the capabilities.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md
- design — [13a — Core pipeline contracts](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md), sections Errors, results and limits through Architecture rules
- design — [13 neutral contracts](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#neutral-contracts), [13 Notes](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#notes)
- design — [02 QueryIR](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#queryir-c-like-pseudocode)
- design — [01 write limit](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), [01 capabilities detection](../../../../arch-data-gateway/detail-design/01-connections.md#capabilities-detection)
- design — [05 tie-breaker and uniqueness](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#tie-breaker-and-uniqueness)
- design — [10 error-code registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry)

## Notes

- Decision: 2026-12-14 (Decisions P1 and P6). First core story, contracts first (old E03 story 1); it takes QueryIR, the registry and the dialect contract from former R4 story 1 and the `dialect-read-not-available` / `dialect-write-not-available` rules from former R5 story 1 and R6 story 1.
- Decision: 2026-12-14 (validation finding "second spec"). The C# contracts, the CLR table, the canonical JSON formats and the fixture snapshot moved verbatim to [13a](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md); the `Owned contracts` heading stays as a pointer; story 17.1 and story 19.4 link to the 13a sections directly.
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). Story 17.1 defines the shared request limits; this story owns `Limits.MaxWriteRows` (1000). `ConnectionPolicy` has no `MaxInsertRows`, `MaxAffectedRows` or ceiling (AC1-16b). `ErrorCodes.WriteLimitExceeded` keeps `write-limit-exceeded` (400).
- Decision: 2026-12-14 (Decision P5 item 2 (2026-12-14), implementing P4 item 3). `WriteForm.SuppliedKeyQuery` (default null) is part of the pack contract; `Capabilities.IdentityZeroGenerates` is removed (Decision P4).
- Decision: 2026-12-14 (Decision P3, user). `ColumnInfo.IdentityAlways`, `RawColumn.IdentityAlways`, `Capabilities.IdentityOverride` and `SuppliedIdentity` / `SuppliedIdentityAlways` carry the identity key rule; `identity-override-denied` (403) is in `ErrorCodes`.
- Decision: 2026-12-14 (P1 consolidation). The optional pack members and their defaults requested by the pack and slice refinements are listed with reasons in [13 Notes](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#notes).
- Decision: 2026-12-14 (source: 13 `IDialectPack.Parts` and 13 Notes). The registry derives its three codes from `IDialectPack.Parts`.
- Decision: 2026-12-14 (source: 13 Notes row on `KeyPredicate`; 02 QueryIR). `KeyPredicate` is dropped; an OData key write is a `Where` on the PK, so equivalent GraphQL and OData writes give equal IR, and the U7 write stories decide `key-not-found`.
- Decision: 2026-12-14 (source: 03 SDL generation; the SQL Anywhere pack design). Each pack sets `TableInfo.IsDefaultSchema` (PostgreSQL `public`; roadmap packs their own default schema); Firebird has no schema (`Schema = ""`).
- Decision: 2026-12-14 (source: 03 query and mutation shapes; 10 data access row). Mutation field names are `create`, `update`, `delete` or `upsert` plus `EntityName.MutationSuffix`.
- Decision: 2026-12-14 (source: 02 upsert contract; 01 capabilities). `Capabilities.UpsertMatchesAnyUniqueKey` drives `upsert-ambiguous-key`; it stays in the contract for the roadmap MySQL and MariaDB packs and is false for PostgreSQL and Firebird.
- Decision: 2026-12-14 (source: 13 Notes row on `IErrorMapper`). `IErrorMapper.Map` stays the connect-phase member; `MapExecution` defaults to null (`database-error`).
- Decision: 2026-12-14 (Decisions N4 and O2). Built on unit and golden tests with fake packs; no database is involved, so no environment can block it.
- Assumption: `Parse` and `DetectAsync` signal failure by throwing `GatewayException` with a registry code, because their 13 signatures return no `Result`.
- Assumption: the test runner and the architecture-test library follow the HexaSync repositories; story 17.1 owns the test project scaffolding.
- Waits on 17.1 because: story 17.1 creates the gateway solution and the test projects that the core projects join.
- Risk: high — every later core part, the PostgreSQL and Firebird packs and every roadmap pack compile against these contracts; a wrong signature ripples through every slice.
- Extra check: before story 19.2 starts, a second reviewer compares the compiled public API of `Beehexa.Rdbms.Core` with 13a, member by member.
- Decision: 2026-12-14 (Decision Y15, architect R&D; PR review finding 3). `EntityNaming` escapes a leading `__` (GraphQL October 2021 §2.1.9) before collision resolution and allocates names against the generated type names and the filter combinators `and` and `or` (AC1-6b; [13a entity naming](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#entity-naming)).
- Decision: 2026-12-14 (Decisions Y16 and Y18, architect; PR review findings 4 and 6). `ISqlGenerator.Generate` takes the validated `TableInfo`; `RawTable` and `TableInfo` gain `TransactionalWrites` (default true) ([13a](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#notes)).
- Decision: 2026-12-14 (Decision Z3). Release 1 registers only the PostgreSQL pack (U3) and the Firebird pack (U9); `DialectId.Scheduled` is `[postgresql, firebird]`, and the reserved ids `sqlanywhere`, `mysql`, `mariadb`, `sqlserver` and `oracle` answer `dialect-not-supported` until their roadmap packs return ([13a dialect registry](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#dialect-registry)). The version-variant case (AC1-5) keeps a test pack as a unit seam; PostgreSQL has one `SyntaxFor` variant for 12–19.
- Decision: 2026-12-14 (Decision Z2). The MCP key error code is roadmap and leaves `ErrorCodes` and AC1-17; no other roadmap MCP or system-mode code is declared here.
- Decision: 2026-12-14 (Decision Z4). Built in U3; its unit and golden tests move it to review, and it is done when the console check of story 19.4 passes. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (architect r16; closes the 13a source conflict). The `HttpStatus` sentence of [13a errors, results and limits](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#errors-results-and-limits) no longer lists the roadmap MCP key code; it now matches the 13a code block, Decision Z2 and AC1-17, which this story keeps unchanged.
