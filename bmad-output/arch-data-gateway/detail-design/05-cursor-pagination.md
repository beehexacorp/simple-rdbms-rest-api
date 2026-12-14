# 05 — Cursor pagination

**Answer first.** Reads page by keyset, never by offset. The caller picks the order columns in `X-Cursor-Columns`. The server appends the primary key as a tie-breaker. The cursor is an opaque base64url JSON payload signed with HMAC-SHA256. It is bound to the connection, table, order, filter hash and schema hash. Each dialect uses its best supported seek form (decision 2026-12-11): a row-value comparison on PostgreSQL, and an OR-expanded predicate with a redundant leading bound on MySQL, SQL Server 2012+, Oracle and Firebird. The cursor layout and validation follow Data API builder (DAB) ([dab-and-keyset-r3-1.md](../../research-data-gateway/digests/dab-and-keyset-r3-1.md) A1–A5), with an HMAC signature added. The executor fetches n+1 rows to set `hasNextPage` without running a COUNT. Basis: D4 in [ideas.md](../../brainstorm-data-gateway/ideas.md); [web-r1-1.md](../../research-data-gateway/digests/web-r1-1.md) C7, C12–C15; AD-8 and AD-19 in the [spine](../arch-data-gateway.md).

## Inputs

| Input | GraphQL | OData | Default |
|---|---|---|---|
| Order columns | `X-Cursor-Columns` or `orderBy` (a list of single-key objects, in list order; [03](03-graphql.md#query-and-mutation-shapes)) | `X-Cursor-Columns` or `$orderby` | PK columns |
| Direction | `orderBy: [{ col: DESC }]` per item | `$orderby col desc` | asc |
| Page size | `first`, else `X-Page-Size` | `Prefer: odata.maxpagesize`, else `X-Page-Size` (`$top` is the total cap, [04](04-odata.md#supported-query-options)) | 50; over `policy.maxPageSize` (≤ 1,000) → 400 `page-size-exceeded`, never clamped |
| Position | `after` | `$skiptoken` | none (first page) |

If both the header and the protocol order are given, they must match exactly; otherwise the request fails with `cursor-order-mismatch`.

## Tie-breaker and uniqueness

1. Resolve the columns against the snapshot. Hidden or unknown columns fail with `unknown-column`.
2. Append every PK column that the list does not already contain, in ascending order, as DAB does (r3-1 R3). When no order is given, the order is the PK (r3-1 R5).
3. If the table has no PK, use the smallest unique index whose columns are all NOT NULL. A unique key with an empty column list (a functional or expression index, e.g. MySQL 8.0.13+) is skipped.
4. Views (no PK or index in the catalog): the caller may declare unique cursor columns in `X-Cursor-Columns` (decision 2026-12-12). The gateway trusts the declaration, binds it into the token and cannot verify uniqueness; duplicates in a declared set may skip or repeat rows, which the PRD documents as the caller's responsibility.
5. Otherwise (no PK, no unique NOT NULL index, no declaration) only a single page is served: `first ≤ maxPageSize` (larger → `page-size-exceeded`), `hasNextPage` reflects n+1 but no `endCursor` is issued, and `after` fails with `cursor-requires-unique-key`.
6. Column types allowed in a cursor: numbers, strings, dates and times, GUIDs, booleans. Binary, Json, Xml and LOB columns (`NativeColumnType.IsLob`, such as a Firebird text BLOB or SQL Server `text`) fail with `cursor-column-type`.

## Token format

```json
{ "v": 1, "c": "01JF…", "t": "sales.orders", "o": [["created_at","a"],["id","a"]],
  "k": ["2026-12-01T00:00:00Z", 42], "n": [false, false],
  "f": "sha256:9c1e…", "s": "sha256:5ab0…", "iat": 1765440000 }
```

| Field | Meaning |
|---|---|
| `v` | Token version |
| `c` | Connection id |
| `t` | Table (snapshot name) |
| `o` | Order columns and directions, including the tie-breaker |
| `k` | Last row's values for `o` |
| `n` | Whether each value is NULL |
| `f` | Hash of the canonical filter (QueryIR `Where` serialized) and the projection's table |
| `s` | Snapshot hash |
| `iat` | Issued at (s) |

The `o` and `k` pair is the DAB cursor list `{column, value, direction}` (r3-1 R1), stored compactly. Unlike DAB, whose plain base64 is unsigned and readable (r3-1 R2), the token is signed. Our columns are snapshot names, so exposing them is acceptable.

Encoding: `base64url(json) + "." + base64url(HMAC-SHA256(key, json))`. The HMAC key is derived through the Data Protection purpose `cursor-hmac` ([00](00-system-store-and-bootstrap.md)), so a token from another installation fails. Values keep their type through the snapshot column type, so decimals are strings and dates use ISO 8601 with the column precision ([02](02-query-ir-and-dialects.md#binding-rules-decision-2026-12-12)). System-entity list cursors ([11](11-system-entity-list-contract.md#cursor)) use the same codec with the separate purpose `rdbms.list-cursor.v1`.

## Invalidation rules

| Condition | Result |
|---|---|
| Bad signature, base64, JSON or type conversion (any decode exception, as in DAB r3-1 R4) | 400 `cursor-invalid`; detail only in dev mode |
| A PK column is missing from `o`, an order column differs in name **or direction**, or `o` has extra columns (DAB r3-1 R4) | 400 `cursor-invalid` |
| `c`, `t`, `o` or `f` differ from the request | 400 `cursor-invalid` (detail names the field) |
| `s` differs from the current snapshot hash | 409 `cursor-stale-schema`; the client restarts from page 1 |
| `iat` older than 24 h (Assumption) | 400 `cursor-expired` |
| `after` given where no cursor can be issued (rule 5) | 400 `cursor-requires-unique-key` |
| Binary, LOB, Json or Xml cursor column | 400 `cursor-column-type` |
| A row was inserted or deleted between pages | No error. Keyset reads continue after the last key: no duplicates, and rows inserted earlier in the order are not returned. |

These five `cursor-*` codes plus `cursor-order-mismatch` are the complete set, defined in the [error-code registry](10-minimal-api-catalog.md#error-code-registry) and used unchanged by the R5 stories. Nullable cursor columns are never rejected; they are normalized ([NULL handling](#null-handling)).

## Per-dialect seek form

Each dialect compiles the same `CursorPosition` into its best supported form. Rows are in plan order (Decision Z3, 2026-12-14): PostgreSQL is the reference dialect and Firebird the second release-1 dialect; the roadmap dialects keep their designed forms in roadmap order, and Oracle is set aside and kept for reference only. Each dialect's final form is owned by its [dialect design](dialects/postgresql.md) and the Read SQL story of its dialect pack (`ISqlSyntax`; the base generator builds the predicate, Decisions O3 and P1). Sources: [dab-and-keyset-r3-1.md](../../research-data-gateway/digests/dab-and-keyset-r3-1.md) K1–K10; MariaDB and SQL Anywhere rows from their SQL references, confirmed by golden tests (Decision N4).

| Dialect (minimum) | Seek predicate | Limit | Evidence |
|---|---|---|---|
| PostgreSQL (release 1, reference) | `(a, b, id) > (@p0, @p1, @p2)` when every column has the same direction (`<` for all DESC) and is NOT NULL; otherwise OR-expanded | `LIMIT n` | Row values are index-friendly (K1) |
| Firebird 3+ (release 1) | OR-expanded + leading bound | `FETCH FIRST n ROWS ONLY` | Row values not documented (K10); FETCH accepts a parameter (K9) |
| SAP SQL Anywhere 17 (roadmap 1) | OR-expanded + leading bound | `SELECT TOP n` (`START AT` never used) | Row-value range comparison is not documented as a search condition (Assumption) |
| MySQL 8.0.19 (roadmap 2) | OR-expanded + leading bound | `LIMIT n` | A row constructor gets no index access (K2, K3) |
| MariaDB 10.5 (roadmap 3) | OR-expanded + leading bound | `LIMIT n` | Row constructors compare correctly but a row-constructor `>` gets no range scan (same optimizer limitation as MySQL) |
| SQL Server 2012+ (roadmap 4) | OR-expanded + leading bound | `SELECT TOP (n)` | No row values (K4); OFFSET/FETCH is 2012+ and equivalent (K6) |
| SQL Server 2008 (roadmap 5) | OR-expanded + leading bound | `SELECT TOP (n)` | `TOP (n)` exists since 2005; no `OFFSET/FETCH` (Decision N1) |
| Oracle 12c+ (set aside, Decisions O1 and Z3) | OR-expanded + leading bound | `FETCH FIRST n ROWS ONLY` | ORA-01796 on row-value ranges (K4, K7) |

### OR-expanded predicate (DAB algorithm)

This is DAB's `MakePaginationInequality` (r3-1 R6). For order `(a ASC, b ASC, id ASC)` and last key `(x, y, z)`:

```
a > x
OR (a = x AND b > y)
OR (a = x AND b = y AND id > z)
```

A DESC column uses `<`. Each value is a typed parameter (r3-1 R8).

### Leading bound

We add a redundant bound on the first column, `a >= x` (ASC) or `a <= x` (DESC), joined with `AND`. It lets the optimizer use an index range scan on `a` (r3-1 K5). DAB does not emit it. It is emitted only when the order has two or more columns and either `a` is NOT NULL, or `a` is nullable, DESC (NULLS FIRST) and `x` is not NULL (`a <= x`). For a nullable ASC column (NULLS LAST) `a >= x` would drop the NULL rows that sort after `x`, so no bound is emitted; with a NULL `x` it is never emitted. Corrected 2026-12-14 by [core story 5](../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md), which holds the exact goldens.

### Generated SQL per dialect

Order `(created_at ASC, id ASC)`, last key `('2026-12-01T00:00:00Z', 42)`, page size 50:

| Dialect | WHERE seek part | Tail |
|---|---|---|
| PostgreSQL (reference) | `("created_at", "id") > (@p0, @p1)` | `ORDER BY "created_at", "id" LIMIT 51` |
| Firebird 3+ | `"created_at" >= @p0 AND ("created_at" > @p1 OR ("created_at" = @p2 AND "id" > @p3))` | `ORDER BY "created_at", "id" FETCH FIRST 51 ROWS ONLY` |
| SQL Anywhere 17 (roadmap) | `"created_at" >= ? AND ("created_at" > ? OR ("created_at" = ? AND "id" > ?))` | `SELECT TOP 51 … ORDER BY "created_at", "id"` |
| MySQL, MariaDB (roadmap) | `` `created_at` >= @p0 AND (`created_at` > @p1 OR (`created_at` = @p2 AND `id` > @p3)) `` | ``ORDER BY `created_at`, `id` LIMIT 51`` |
| SQL Server 2012+ and 2008 (roadmap) | `[created_at] >= @p0 AND ([created_at] > @p1 OR ([created_at] = @p2 AND [id] > @p3))` | `SELECT TOP (51) … ORDER BY [created_at], [id]` |
| Oracle 12c+ (set aside) | `"CREATED_AT" >= :p0 AND ("CREATED_AT" > :p1 OR ("CREATED_AT" = :p2 AND "ID" > :p3))` | `ORDER BY … FETCH FIRST 51 ROWS ONLY` |

Mixed directions, for example `(created_at DESC, id ASC)` on PostgreSQL, fall back to the OR-expanded form: `"created_at" <= @p0 AND ("created_at" < @p1 OR ("created_at" = @p2 AND "id" > @p3))`. Full statements are in [02](02-query-ir-and-dialects.md#generated-sql-examples).

## NULL handling

Engines sort NULL differently. PostgreSQL and Oracle treat NULL as largest. SQL Server (2012+ and 2008), MariaDB and MySQL treat it as lowest. Firebird documents NULLS FIRST as its default (r3-1 K6–K9). SAP SQL Anywhere sorts NULL lowest in ASC (its pack design, SA-N1); it has no `NULLS FIRST/LAST` clause, so it always gets the explicit `CASE` key. The gateway makes the order explicit. DAB compares a NULL cursor value with `>` and so stops at NULLs (r3-1 R7). We fix that with the branches below:

| Case | Rule |
|---|---|
| Cursor column NOT NULL | Plain comparison |
| Nullable, dialect has `NULLS FIRST/LAST` (PG, Oracle, Firebird) | Emit `NULLS LAST` for ASC and `NULLS FIRST` for DESC. Predicate below. |
| Nullable, no NULLS clause (MariaDB, MySQL, SQL Anywhere, SQL Server incl. 2008) | Order by `CASE WHEN col IS NULL THEN 1 ELSE 0 END, col` (ASC) or `CASE WHEN col IS NULL THEN 1 ELSE 0 END DESC, col DESC` (DESC) to get the same semantics |

Predicate for a nullable column `a` with last value `x` (NULL behaves as larger than every value: last for ASC, first for DESC):

| Direction | Last `a` | "after" condition on `a` |
|---|---|---|
| ASC (NULLS LAST) | non-null `x` | `(a > x OR a IS NULL)` for strictly after; equality branch `a = x` |
| ASC (NULLS LAST) | NULL | Strictly after: no row on `a` (the branch is omitted); equality branch `a IS NULL` |
| DESC (NULLS FIRST) | non-null `x` | `a < x` for strictly after; equality branch `a = x` |
| DESC (NULLS FIRST) | NULL | `a IS NOT NULL` for strictly after; equality branch `a IS NULL` |

The equality branch for a NULL key uses `IS NULL`, never `= NULL` (as DAB does, r3-1 R6). The PostgreSQL row-value form is never used when a cursor column is nullable.

## n+1 fetch

1. Compile with `Limit = pageSize + 1`.
2. Read at most `pageSize + 1` rows.
3. If `pageSize + 1` rows come back, set `hasNextPage=true`, drop the extra row and build `endCursor` from the last kept row.
4. Build a per-edge `cursor` for GraphQL edges. For OData, build the token only for `@odata.nextLink`.
5. `hasPreviousPage` is `false` in v1 because `before`/`last` are deferred.

Total count runs a separate `SELECT COUNT(*)` with the same filter, and only when `policy.allowCount` is set.

## Worked example

Table `orders(id PK, created_at NOT NULL, status)`. Header `X-Cursor-Columns: created_at`, page size 2.

| id | created_at |
|---|---|
| 40 | 2026-11-30T09:00 |
| 41 | 2026-11-30T09:00 |
| 42 | 2026-12-01T00:00 |
| 43 | 2026-12-01T00:00 |
| 44 | 2026-12-02T00:00 |

```mermaid
sequenceDiagram
  participant C as Client
  participant G as Gateway
  participant T as Target DB
  C->>G: page 1 (no cursor), size 2
  G->>T: ORDER BY created_at, id LIMIT 3
  T-->>G: 40, 41, 42
  G-->>C: 40, 41; hasNextPage=true; endCursor k=[09:00, 41]
  C->>G: page 2 after=endCursor
  G->>G: Verify HMAC, c/t/o/f/s
  G->>T: WHERE created_at > @p0 OR (created_at = @p1 AND id > @p2) ... LIMIT 3
  T-->>G: 42, 43, 44
  G-->>C: 42, 43; hasNextPage=true
  C->>G: page 3
  G->>T: ... LIMIT 3
  T-->>G: 44
  G-->>C: 44; hasNextPage=false; no nextLink
```

The tie on `09:00` between rows 40 and 41 resolves through the `id` tie-breaker. Without the tie-breaker, row 41 could be skipped or repeated.

## Tests

| Test | Expectation |
|---|---|
| Ties on every cursor column | Every row appears once across pages |
| Nullable cursor column, per dialect | Same row sequence on PostgreSQL and Firebird in release 1 (goldens per dialect epic); SQL Anywhere, MySQL, MariaDB and SQL Server add theirs when their roadmap packs return |
| Tampered token (one byte) | 400 `cursor-invalid` |
| Token with a direction flipped or a PK column removed (re-signed in a test) | 400 `cursor-invalid` |
| `EXPLAIN` of page 2 per dialect | Index range scan on the leading cursor column (PG row value; others with the leading bound) |
| Snapshot refreshed between pages | 409 `cursor-stale-schema` |
| Different `$filter` with an old token | 400 `cursor-invalid` |

## Notes

- Decision: 2026-12-14 (P1 consolidation). SAP SQL Anywhere sorts NULLs lowest in ascending order (SQL Anywhere pack). The tie-breaker skips unique keys with no columns (MySQL functional indexes), and LOB columns are named in rule 6 (`KeysetOrderResolver`, core story 1).
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). The per-dialect seek table lists PostgreSQL (reference) and Firebird as release 1 (Decision Z3), then the roadmap dialects in roadmap order (SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+, SQL Server 2008 / 2008 R2) with Oracle set aside; the seek forms themselves are unchanged. The nullable-column test row covers the release-1 dialects.
