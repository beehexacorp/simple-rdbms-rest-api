# Dialect — Oracle

**Roadmap — not in this plan (Decision Z3, user, 2026-12-14).** Release 1 ships only the PostgreSQL (reference) and Firebird dialect packs. This design is kept for the Product Roadmap item [Further dialect adapters](../../../../docs/ProductRoadmap.md#further-dialect-adapters); Oracle is set aside: it has no roadmap position and returns only when the user brings it back. It binds no release-1 slice, and its sources, versions and decisions are rechecked before the pack returns to a plan.

**Answer first.** This file is the canonical detail design of the `oracle` dialect: how the gateway connects, analyzes the catalog, maps native types to the normalized snapshot (and from there to GraphQL SDL and OData CSDL), and compiles QueryIR reads and writes into Oracle SQL with parameters only. The dialect-neutral pipeline (QueryIR, validator, translators, base SQL generator, executor) is in [02](../02-query-ir-and-dialects.md) and [13](../13-core-pipeline-and-dialect-packs.md); this dialect supplies only its dialect pack (`IConnectionProvider`, `ISqlSyntax`, `ISchemaReader`, `ITypeMapper`, `IErrorMapper`; Decision P1). Plan slot 9 of Firebird (1) → SAP SQL Anywhere (2) → PostgreSQL (3) → MySQL (4) → MariaDB (5) → SQL Server 2012+ (6) → other Linux-installable engines in the PRD list (7, none today) → SQL Server 2008 / 2008 R2 (8); Oracle (9) ignored for now (Decision O1).

Status: Ignored for now by user decision O1 (2026-12-14), set aside by Decision Z3; kept as a placeholder, not refined or scheduled until the user brings Oracle back.

| Item | Value |
|---|---|
| Dialect id | `oracle` |
| Versions | Oracle AI Database 26ai first; 12c minimum (ignored for now, Decision O1) |
| Driver | Oracle.ManagedDataAccess.Core 23.26.401 |
| Connect story | [Connect to Oracle (placeholder)](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-oracle/tickets/story-connect-oracle.md) (Decision P1) |
| Delivery epic (dialect pack) | [epic-gw-dialect-oracle](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-oracle/epic-gw-dialect-oracle.md) |
| Research digest | [dialect-oracle](../../../research-data-gateway/digests/dialect-oracle.md) |

## Sources to read

- Oracle Database SQL Language Reference: `FETCH FIRST`, `MERGE`, `RETURNING INTO`, ORA-01796
- Oracle data dictionary: `ALL_TABLES`, `ALL_VIEWS`, `ALL_TAB_COLUMNS`, `ALL_CONSTRAINTS`, `ALL_CONS_COLUMNS`, `ALL_TAB_COMMENTS`
- ODP.NET Core 23.26.401 documentation: `BindByName`, `OracleDbType`, `OracleDecimal`

## Analyze — catalog queries

Moved from [06 introspection](../06-analyze-and-annotations.md#introspection-per-dialect) (Assumptions until confirmed against the reference). Exact SQL text is written in the refinement pass and fixed by golden tests.

| Item | Catalog source |
|---|---|
| Tables, views | `ALL_TABLES`, `ALL_VIEWS` |
| Columns | `ALL_TAB_COLUMNS` ✅ C18 |
| PK, unique | `ALL_CONSTRAINTS` (P, U) + `ALL_CONS_COLUMNS` |
| FK | `ALL_CONSTRAINTS` (R) |
| Identity / computed | `IDENTITY_COLUMN` ✅ C18 |
| Comments | `ALL_TAB_COMMENTS`, `ALL_COL_COMMENTS` |
| Row estimate | `ALL_TABLES.NUM_ROWS` |

| Check | Query |
|---|---|
| Health check (after open) | `SELECT 1 FROM DUAL` |
| Drift fingerprint rows | `ALL_TAB_COLUMNS` for the owner: names + `STANDARD_HASH(owner || '|' || table_name || '|' || column_name || '|' || data_type || '|' || nullable, 'SHA256')` `ORDER BY owner, table_name, column_id` (binary sort: `NLSSORT(…, 'NLS_SORT=BINARY')`) |

## Type map — native type → snapshot type → GraphQL → EDM

Moved from [02 type map](../02-query-ir-and-dialects.md#type-map-normalized-snapshot-types). Unmapped native types → column `unsupported`, hidden from projections, reported by analyze.

| Native type | Snapshot `ScalarType` | GraphQL scalar (SDL) | EDM type (CSDL) |
|---|---|---|---|
| VARCHAR2, NVARCHAR2, CHAR, NCHAR, CLOB | String | String | Edm.String |
| NUMBER(p≤4,0) | Int16 | Int | Edm.Int16 |
| NUMBER(5–9,0) | Int32 | Int | Edm.Int32 |
| NUMBER(10–18,0) | Int64 | BigInt (custom scalar) | Edm.Int64 |
| NUMBER(p≤28,s) | Decimal | Decimal (string) | Edm.Decimal |
| NUMBER(p>28) or NUMBER without precision | BigDecimal | Decimal (string) | Edm.Decimal |
| BINARY_FLOAT | Single | Float | Edm.Single |
| BINARY_DOUBLE, FLOAT | Double | Float | Edm.Double |
| NUMBER(1) (Assumption) | Boolean | Boolean | Edm.Boolean |
| DATE, TIMESTAMP | DateTime | DateTime (no offset) | Edm.DateTimeOffset (offset `Z`, value not converted) |
| TIMESTAMP WITH TIME ZONE | DateTimeOffset | DateTime | Edm.DateTimeOffset |
| RAW(16) | Guid | ID | Edm.Guid |
| BLOB, RAW | Binary | Base64 | Edm.Binary |
| JSON (21c+) | Json | String | Edm.String |
| XMLTYPE | Xml | String | Edm.String |

## Syntax per area

Moved from [02 per-dialect compilation](../02-query-ir-and-dialects.md#dialect-compiler-contract).

| Area | Oracle |
|---|---|
| Quote | `"X"` |
| Param | `:p0` (`BindByName=true`) |
| Seek predicate | OR-expanded + leading bound |
| Limit | `FETCH FIRST n ROWS ONLY` |
| NULL order | `NULLS FIRST/LAST` |
| Returning | `RETURNING INTO` (deferred) → re-select by PK |
| Never emitted | — |
| Offset | never |
| Upsert | `MERGE INTO "T" tgt USING (SELECT :p0 AS "ID", … FROM dual) src ON (tgt."ID" = src."ID") WHEN MATCHED THEN UPDATE … WHEN NOT MATCHED THEN INSERT …` |
| Returned row after upsert | re-select by PK |
| Schema-drift errors → 409 `schema-drift` | ORA-00942 (table or view does not exist) / ORA-00904 (invalid identifier) |

## Binding rules (moved from 02)

| Rule | Detail |
|---|---|
| Decimals beyond .NET `decimal` | `NUMBER(p>28)` and `NUMBER` without precision read with `OracleDecimal.ToString()` |
| Bind by name | `OracleCommand.BindByName = true` (Assumption: the driver default is positional) |

## Generated SQL examples

Oracle 12c+ (ORA-01796 rules out row-value ranges), and the 11g wrapper (reference only, not built):

```sql
SELECT "ID", "STATUS", "TOTAL", "CREATED_AT" FROM "SHOP"."ORDERS"
WHERE ("STATUS" IN (:p0, :p1) AND ("TOTAL" > :p2 OR "CUSTOMER_ID" IS NULL))
  AND "CREATED_AT" >= :p3
  AND ("CREATED_AT" > :p4 OR ("CREATED_AT" = :p5 AND "ID" > :p6))
ORDER BY "CREATED_AT" ASC, "ID" ASC
FETCH FIRST 51 ROWS ONLY

SELECT * FROM (
  SELECT "ID", "STATUS", "TOTAL", "CREATED_AT" FROM "SHOP"."ORDERS"
  WHERE (...same...) ORDER BY "CREATED_AT" ASC, "ID" ASC
) WHERE ROWNUM <= 51
```

Oracle binding by name requires `OracleCommand.BindByName = true` (Assumption: the driver default is positional).

## Open questions

- Ignored for now by user decision O1 (2026-12-14); no question is worked on until the user brings Oracle back

## Testing

Golden tests from QueryIR through the base SQL generator with this dialect pack to the exact Oracle SQL and parameters, with mocked drivers, are the CI gate; protocol → QueryIR is tested once in the core translators ([13](../13-core-pipeline-and-dialect-packs.md#testing-at-the-seams), Decision P1). A designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test) checks the claims listed in the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md); every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported ([testing policy](../../arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).

## Notes

- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). Oracle stays set aside (Decisions O1 and Z3) with no roadmap position; a roadmap banner was added under the title. The design content is unchanged and binds no release-1 slice.
