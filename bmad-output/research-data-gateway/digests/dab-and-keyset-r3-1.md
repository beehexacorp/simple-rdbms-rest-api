# Digest r3-1 — Data API builder algorithms and keyset pagination per dialect

**Answer first.** Data API builder (DAB) builds an opaque cursor as base64 of a JSON array of `{EntityName, FieldName, FieldValue, Direction}`, always appends every primary-key column as a tie-breaker, and on decode rejects any token whose fields do not match the current ORDER BY columns by name and direction. It emits one **OR-expanded** keyset predicate for every database and fetches `first + 1` rows. For our gateway, row-value comparison is worth using only on PostgreSQL. MySQL, SQL Server, Oracle and Firebird get the OR-expanded form with a redundant leading range bound.

| Item | Value |
|---|---|
| Collected | 2026-12-11 |
| DAB source | `github.com/Azure/data-api-builder`, commit `5c0b6e67568745d0589f17431b14e2dd2da93bb0` (main on 2026-12-11), MIT. Permalink base: `https://github.com/Azure/data-api-builder/blob/5c0b6e67568745d0589f17431b14e2dd2da93bb0/` |
| Method | Read source at the pinned commit through raw GitHub, plus official vendor docs. No packages installed or run. |
| Not verified | Behavior of the source on a live engine. Firebird row-value support, which the docs do not mention. Oracle 11g `ROWNUM` details, which were not re-fetched in this round. |

## Claims

Paths are relative to the permalink base.

| # | Claim | Source | Date | Confidence |
|---|---|---|---|---|
| R1 | A cursor field is `NextLinkField { EntityName, FieldName (exposed name), FieldValue, ParamName, Direction }`, and Direction defaults to ASC | `src/Core/Resolvers/SqlPaginationUtil.cs:182-204` | 2026-12-11 | High |
| R2 | The cursor is `Base64Encode(JsonSerializer.Serialize(cursorJson))`, with nulls omitted (`WhenWritingNull`). The source comment says "Base64 encoding does not provide confidentiality, so every cursor field must be readable by the caller." It has no signature. | `SqlPaginationUtil.cs:208, 239, 311, 581-593` | 2026-12-11 | High |
| R3 | The ORDER BY columns go into the cursor first. Every primary-key column that is not already there is then appended, "to break ties between result set records" | `SqlPaginationUtil.cs:222-306` (comment at 280-286) | 2026-12-11 | High |
| R4 | Decode: base64 decode → deserialize → map exposed names to backing columns (an unknown name fails) → require every PK column → require every ORDER BY column with the **same direction** → reject extra columns. Format, cast, JSON and decoder exceptions all become `400 BadRequest` with the text "… is not a valid pagination token" (details only in development mode) | `SqlPaginationUtil.cs:345-480` | 2026-12-11 | High |
| R5 | Default order = PK columns (`PrimaryKeyAsOrderByColumns`). The limit is `first + 1` so that `hasNextPage` needs no COUNT | `src/Core/Resolvers/Sql Query Structures/SqlQueryStructure.cs:296, 339, 364-372` | 2026-12-11 | High |
| R6 | Keyset predicate (all DBs, in the base builder): for n columns, `(c1 op v1) OR (c1 = v1 AND c2 op v2) OR …`. `op` is `>` for ASC and `<` for DESC. In the equality prefix, a null value becomes `IS NULL` | `src/Core/Resolvers/BaseSqlQueryBuilder.cs:55-131` | 2026-12-11 | High |
| R7 | For a null cursor value at the compared position, DAB still emits `col > @param` with a NULL parameter. That evaluates to UNKNOWN, so DAB does **not** fully page across nullable order columns | Inferred from `BaseSqlQueryBuilder.cs:100-104` and `SqlQueryStructure.cs:665-668` | 2026-12-11 | Medium (code reading, not run) |
| R8 | Cursor values are bound as typed DB parameters, converted through the column's system type | `SqlQueryStructure.cs:655-672` | 2026-12-11 | High |
| R9 | Limit syntax: MSSQL `SELECT TOP {limit}`; PostgreSQL and MySQL `LIMIT {limit}`. The limit is a server-computed integer, not a parameter | `MsSqlQueryBuilder.cs:51`; `PostgresQueryBuilder.cs:55`; `MySqlQueryBuilder.cs:52` | 2026-12-11 | High |
| R10 | GraphQL filter operators: `eq, neq, gt, gte, lt, lte, contains, notContains, startsWith, endsWith, isNull, in`, combined with `and` / `or` lists | `src/Service.GraphQLBuilder/Queries/StandardQueryInputs.cs:30-53`; `src/Core/Models/GraphQLFilterParsers.cs:134-140, 715-781` | 2026-12-11 | High |
| R11 | `contains`/`notContains`/`startsWith`/`endsWith` map to `LIKE`/`NOT LIKE` with `%` added after the value is escaped. `EscapeLikeString` escapes `\`, `%`, `[`, `]`, `_` with a backslash. `isNull: true/false` maps to `IS` / `IS NOT` | `GraphQLFilterParsers.cs:742-781, 875-883` | 2026-12-11 | High |
| R12 | OData: DAB builds an `EdmModel` at runtime. Each entity gets an `EdmEntityType`, each column an `AddStructuralProperty` with an EDM type from the CLR type (`GetEdmPrimitiveTypeFromSystemType`), and the PK columns become key properties. All entity sets go in one `EdmEntityContainer` | `src/Core/Parsers/EdmModelBuilder.cs:21-140` | 2026-12-11 | High |
| R13 | OData `$filter` uses `new ODataUriParser(model, relativeUri).ParseFilter()`. `ODataASTVisitor : QueryNodeVisitor<string>` overrides only BinaryOperator, UnaryOperator, SingleValuePropertyAccess, Constant (parameterized) and Convert nodes | `src/Core/Parsers/FilterParser.cs:61-96`; `src/Core/Parsers/ODataASTVisitor.cs:16-106` | 2026-12-11 | High |
| R14 | Mutations: PG uses `INSERT … RETURNING`, `UPDATE … RETURNING`, and upsert as update-then-insert CTE with an upsert marker column. MSSQL uses `OUTPUT` unless a DML trigger exists (then a re-select), and upsert takes `WITH (UPDLOCK, HOLDLOCK)` to avoid lock-conversion deadlocks. All are keyed by PK | `PostgresQueryBuilder.cs:77-211`; `MsSqlQueryBuilder.cs:75-360` | 2026-12-11 | High |
| K1 | "Db2 (only LUW, since 10.1) and PostgreSQL (since 8.4) … have a proper support of row value predicates" | use-the-index-luke.com/sql/partial-results/fetch-next-page | page undated; fetched 2026-12-11 | High |
| K2 | "MySQL evaluates row value expressions correctly but cannot use them as access predicate during an index access." | same | fetched 2026-12-11 | High |
| K3 | MySQL 8.0 manual: a row constructor that does not cover an index prefix limits index use. "Rewriting the row constructor expression using an equivalent nonconstructor expression may result in more complete index use." | dev.mysql.com/doc/refman/8.0/en/row-constructor-optimization.html | fetched 2026-12-11 | High |
| K4 | "The Oracle database supports row values in principle, but cannot apply range operators on them (ORA-01796)." "SQL Server 2017 does not support row values at all." | use-the-index-luke.com (K1 page) | fetched 2026-12-11 | High |
| K5 | Workaround: keep a redundant leading range predicate `a <= ?` (or `>=`) next to the OR-expansion, "so all databases can use the index" | same | fetched 2026-12-11 | High |
| K6 | SQL Server `OFFSET`/`FETCH` apply to SQL Server 2012 (11.x)+. `TOP` cannot be combined with OFFSET/FETCH in one scope. "`NULL` values are treated as the lowest possible values." No NULLS FIRST/LAST syntax | learn.microsoft.com/sql/t-sql/queries/select-order-by-clause-transact-sql (updated 2026-11-02) | 2026-11-02 | High |
| K7 | Oracle 19c: the `row_limiting_clause` (`OFFSET … FETCH FIRST|NEXT n ROWS ONLY`) cannot be used with `FOR UPDATE`. "NULLS LAST is the default for ascending order, and NULLS FIRST is the default for descending order." | docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/SELECT.html | fetched 2026-12-11 | High |
| K8 | MySQL: "NULL values are presented first if you do ORDER BY … ASC and last if you do ORDER BY … DESC." The manual shows no NULLS FIRST/LAST syntax | dev.mysql.com/doc/refman/8.0/en/working-with-null.html | fetched 2026-12-11 | High (no-syntax claim: Medium) |
| K9 | Firebird 3.0/5.0: `FIRST/SKIP` (after SELECT), `ROWS m [TO n]` (after ORDER BY, accepts integer expressions), and `OFFSET … FETCH FIRST|NEXT n ROWS ONLY` (literal or parameter only; cannot be combined with ROWS or FIRST/SKIP). ORDER BY accepts `NULLS FIRST|LAST`, and the reference says "NULLS FIRST is the default" | firebirdsql.org fblangref30 and fblangref50 DML chapters | fetched 2026-12-11 | High. The "OFFSET/FETCH since 3.0" claim is Medium: it is present in the 3.0 reference, but no "added in" note was found |
| K10 | The Firebird 3.0 comparison-predicate section lists only scalar `<expr> op <expr>` and says nothing about row values. A December 2024 firebird-devel thread *proposes* row value constructors | firebirdsql.org fblangref30 predicates; groups.google.com/g/firebird-devel/c/uZV0c-3vACw | fetched 2026-12-11 | Medium (absence of evidence) |

## Per-dialect seek table

| Dialect (minimum) | Seek predicate | Why | Limit syntax | NULL order | NULLS clause |
|---|---|---|---|---|---|
| PostgreSQL 12+ (Assumption on minimum) | Row value `(a, b, id) > (@p0, @p1, @p2)` when all directions are the same and all columns are NOT NULL. Otherwise OR-expanded | K1: index-friendly | `LIMIT n` | NULL is largest | ✅ `NULLS FIRST/LAST` |
| MySQL 8.0 | OR-expanded + redundant leading bound | K2, K3: the row constructor loses index range use | `LIMIT n` | NULL is lowest (K8) | ❌ → `col IS NULL` sort key |
| SQL Server 2012+ | OR-expanded + redundant leading bound | K4: no row values | `SELECT TOP (n)` (DAB R9). `OFFSET 0 ROWS FETCH NEXT n ROWS ONLY` is equivalent (K6) | NULL is lowest (K6) | ❌ → `CASE` sort key |
| Oracle 12c+ | OR-expanded + redundant leading bound | K4: ORA-01796 | `FETCH FIRST n ROWS ONLY` (K7) | NULL is largest for ASC (K7) | ✅ |
| Oracle 11g (only if OQ-3 needs it) | OR-expanded | K4 | `SELECT * FROM (… ORDER BY …) WHERE ROWNUM <= n` (earlier rounds; not re-verified) | as 12c | ✅ |
| Firebird 3+ | OR-expanded + redundant leading bound | K10: no documented row values | `FETCH FIRST n ROWS ONLY` (parameter allowed) or `ROWS n` (K9) | NULLS FIRST default (K9) | ✅ |
| Firebird 2.x (only if OQ-2 needs it) | OR-expanded | K10 | `SELECT FIRST n …` (K9) | Assumption | Assumption |

## Algorithms to adopt from DAB

| # | Algorithm | DAB source | Our change |
|---|---|---|---|
| A1 | Cursor = ordered list of `{column, value, direction}` built from the last row. ORDER BY columns come first, then any PK columns not yet present | R1, R3 | Same order. Values are typed from the snapshot column type |
| A2 | Decode validation: every PK column is present, every ORDER BY column matches by name **and direction**, no extra columns, and every decode failure becomes 400 | R4 | Same checks. We also add an HMAC signature, connection, table, filter and schema binding, because DAB's base64 is unsigned (R2) |
| A3 | OR-expanded keyset `(c1 op v1) OR (c1 = v1 AND c2 op v2) …`, with `>` for ASC and `<` for DESC and typed parameters | R6, R8 | Used for every dialect except the PostgreSQL row-value fast path. We add a redundant leading bound (K5) and correct NULL branches (fixes R7) |
| A4 | Fetch `first + 1` and set `hasNextPage` from the extra row | R5 | Same |
| A5 | Default ORDER BY = PK when the caller gives none | R5 | Same |
| A6 | GraphQL operator set and LIKE mapping with escaping | R10, R11 | Adopt the names `eq … in` and the `and`/`or` lists. We add `nin` and `not` as extensions. The escape character is declared explicitly with `ESCAPE '\'` per dialect |
| A7 | Runtime EDM from metadata: entity type per table, structural property per column, PK as keys, one container | R12 | Same, built from the schema snapshot |
| A8 | `ODataUriParser.ParseFilter` + a `QueryNodeVisitor` that allowlists node kinds | R13 | Same pattern. Our visitor emits QueryIR, not SQL text, and also allows `InNode` and `contains/startswith/endswith` function calls |
| A9 | Mutations keyed by PK. `RETURNING`/`OUTPUT`, with a re-select when a trigger blocks `OUTPUT`. A locked upsert on MSSQL | R14 | Adopt for insert, update and delete. Upsert stays deferred |
