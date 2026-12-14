# Dialect — SQL Server 2008 / 2008 R2

**Roadmap — not in this plan (Decision Z3, user, 2026-12-14).** Release 1 ships only the PostgreSQL (reference) and Firebird dialect packs. This design is kept for the Product Roadmap item [Further dialect adapters](../../../../docs/ProductRoadmap.md#further-dialect-adapters); SQL Server 2008 / 2008 R2 is roadmap position 5 (order: SAP SQL Anywhere 1, MySQL 2, MariaDB 3, SQL Server 2012+ 4, SQL Server 2008 / 2008 R2 5; Oracle set aside). It binds no release-1 slice, and its sources, versions and decisions are rechecked before the pack returns to a plan. The roadmap position line below replaces the former plan slot.

**Answer first.** SQL Server 2008 and 2008 R2 are served by the `2008` variant of the `sqlserver` pack: `SyntaxFor` returns `SqlServerSyntax.V2008` when `ServerInfo` reports major version 10. The generated SQL is **byte-identical** to the [SQL Server 2012+ design](sql-server.md), because that design uses only constructs that exist from 2008. This file therefore lists only the differences:

- `Capabilities` values;
- a token guard and a parity test that prove the SQL is 2008-safe;
- the TLS 1.2 and driver caveats at connect;
- the types that 2008 lacks.

Every other rule (catalog SQL, type map, binding, read and write forms, error map) is the 2012+ design.

Roadmap position 5, the last roadmap dialect (Decision Z3, 2026-12-14; supersedes plan slot 8 of Decision O1): after release 1 (PostgreSQL, Firebird), the roadmap order is SAP SQL Anywhere (1) → MySQL (2) → MariaDB (3) → SQL Server 2012+ (4) → SQL Server 2008 / 2008 R2 (5); Oracle is set aside. No real 2008 environment exists, so every 2008-specific runtime claim is a real-DB claim (RD-SS08-1 … 5).

Status: refined 2026-12-14 from the [research digest](../../../research-data-gateway/digests/dialect-sql-server-2008.md) (claims D1–D12).

| Item | Value |
|---|---|
| Dialect id | `sqlserver` (variant `serverGeneration=2008`) |
| Versions | SQL Server 2008 (10.0) and 2008 R2 (10.50); extended support ended 2019-07-09 (digest D6) |
| Driver | Microsoft.Data.SqlClient 8.0.0, the same as 2012+. No Microsoft support statement for 2008 (digest D7); a fallback is chosen only if the designated real-DB test fails |
| Connect story | [Connect to SQL Server 2008 and 2008 R2](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/tickets/story-connect-sql-server-2008.md) (Decision P1) |
| Delivery epic | [epic-gw-dialect-sql-server-2008](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/epic-gw-dialect-sql-server-2008.md) |
| Research digest | [dialect-sql-server-2008](../../../research-data-gateway/digests/dialect-sql-server-2008.md) |

## Differences from SQL Server 2012+

| Item | 2008 / 2008 R2 | Evidence |
|---|---|---|
| `SyntaxFor` | `SqlServerSyntax.V2008` (`Generation = "2008"`); every member returns the same value as `V2012Plus` | D1, D2, D9 |
| `Capabilities` | `supportsOffsetFetch=false`, `supportsSequences=false`, `serverGeneration="2008"`, `serverNotice="end-of-support"`, the extended `disallowedFunctions` list of the [2012+ capabilities table](sql-server.md#capabilities-from-detectasync); all other fields as 2012+ (including `maxParameters=2098`, `identityOverride=identity-insert` and `maxLikePatternBytes=null`) | D2, D6, D11 |
| Read SQL | Same: `TOP (n)`, OR-expanded seek, `CASE` NULL key; `OFFSET`/`FETCH` never emitted for any generation | D2 |
| Write SQL | Same: `OUTPUT … INTO @out`, `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` + `INSERT … SELECT … WHERE NOT EXISTS`, multi-row `VALUES` (at most 1,000 rows by the core write limit, Decision P5, so no derived-table branch), `SET IDENTITY_INSERT t ON; …; SET IDENTITY_INSERT t OFF;` around a supplied identity key (Decision P3); `MERGE` exists on 2008 but is not used | D1, D9; [SET IDENTITY_INSERT, SQL Server 2008 R2](https://learn.microsoft.com/en-us/previous-versions/sql/sql-server-2008-r2/ms188059(v=sql.105)) (same syntax, one table per session, `ALTER` permission or ownership; accessed 2026-12-14) |
| Catalog SQL | Same files; major 10 uses `columns.sql` (no `generated_always_type`, which is 2016+). Fingerprint rows hashed in C# (`SHA2_256` is 2012+) | D3, D10 |
| Types | `json` and `vector` never appear; every other row of the [2012+ type map](sql-server.md#type-map--native-type--snapshot-type--graphql--edm) applies (`date`, `time`, `datetime2`, `datetimeoffset` exist from 2008) | D1, D12 |
| Errors | Same numbers and mapping as the [2012+ error map](sql-server.md#error-map--driver-error-number--registry-code), including 544 and 8106 → `schema-drift` and 1088 → `identity-override-denied` | D11 (real DB); RD-SS-ID-1 and RD-SS-ID-2 rerun on 2008 |
| Connect, TLS | TLS 1.2 only from 2008 SP4 build 10.0.6547.0 and 2008 R2 SP3 build 10.50.6542.0. The login packet is always encrypted, so `Encrypt=false` does not avoid a TLS mismatch. A TLS failure returns `connect-tls-failed` with the one shared SQL Server hint of the [2012+ Connect story](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-connect-sql-server.md), which names these builds and says that `Encrypt=false` does not avoid TLS; the major version is unknown when the handshake fails, so no version-specific hint exists | D4, D5, D8 |
| Connect, notice | `serverNotice=end-of-support` is shown in the connection detail; it never blocks a request (advisory only) | D6 |

## Analyze — catalog queries

The catalog files of the [2012+ catalog section](sql-server.md#analyze--catalog-queries) run unchanged; `ServerInfo.Version` major 10 (passed to `ReadAsync` and `FingerprintAsync`, core story 1) selects `columns.sql`, not `columns-2016.sql`. Every catalog view and column they use exists on 2008: `sys.objects`, `sys.schemas`, `sys.columns`, `sys.types`, `sys.indexes` (`has_filter`, `is_hypothetical`, `is_disabled`), `sys.index_columns`, `sys.foreign_keys`, `sys.foreign_key_columns` (digest D10), and `sys.extended_properties` and `sys.partitions`, which the 2012+ reader now uses for `MS_Description` comments and row estimates (both 2005+). The health check is the core default `SELECT 1`. The fingerprint query returns the row fields, and the gateway computes each row hash and the fold with the core `CatalogFingerprint.RowHash` and `Fold`, so neither `CONCAT` nor `HASHBYTES('SHA2_256', …)` (both 2012+) is needed (digest D3).

## Syntax per area

Every row of the [2012+ syntax table](sql-server.md#syntax-per-area) applies unchanged: `[x]`, `@p0`, OR-expanded seek with leading bound, `SELECT TOP (n)`, the `CASE` NULL key, `ESCAPE '\'`, `OUTPUT … INTO @out`, `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` + `INSERT … SELECT … WHERE NOT EXISTS`, schema-drift errors 208 / 207. Offset paging is never emitted.

## Type map — native type → snapshot type → GraphQL → EDM

The [2012+ type map](sql-server.md#type-map--native-type--snapshot-type--graphql--edm) applies, binding and read rules included. `json` and `vector` (SQL Server 2025) do not exist on 2008 (digest D12); `date`, `time(n)`, `datetime2(n)` and `datetimeoffset(n)` exist from 2008 (digest D1).

## Guards that keep the SQL 2008-safe

| Guard | Rule |
|---|---|
| Disallowed-token guard | For every golden in `goldens/sqlserver/` and every statement the pack emits in unit tests: after removing bracketed identifiers (`[…]`) and parameter markers (`@p…`), the upper-cased SQL contains none of `OFFSET`, `FETCH`, `MERGE`, `IIF(`, `CHOOSE(`, `CONCAT(`, `CONCAT_WS(`, `FORMAT(`, `TRY_CONVERT(`, `TRY_CAST(`, `TRY_PARSE(`, `PARSE(`, `THROW`, `NEXT VALUE FOR`, `EOMONTH(`, `DATEFROMPARTS(`, `IS DISTINCT FROM`, `GREATEST(`, `LEAST(`, `STRING_AGG(` (word-boundary match) |
| Parity test | Every golden case in `goldens/sqlserver/` is run again with `ServerInfo("Microsoft SQL Server 2008 R2", new Version(10, 50, 6000, 34), capabilities2008)` through `GoldenCase.Load(path) with { Server = … }` (public core loader, P1 consolidation), and the result must equal the same `expect` or `expectError` |

## Testing

Decision: 2026-12-14 (P1 consolidation): `ServerInfo` in the schema reader, `GoldenCase.Load`, `CatalogFingerprint` and the comment and row-estimate fields come from core story 1 and 8. Decision: 2026-12-14 (Decision P3): supplied identity keys use the 2012+ `IDENTITY_INSERT` batch unchanged.

Golden tests are the CI gate, as for 2012+ ([2012+ testing](sql-server.md#testing)). The 2008 epic adds only the two guards above and the Connect unit tests (version 10 detection, capability values, TLS hint). A designated real-DB test (opt-in `[Trait("Category","RealDb")]`) runs only when the user provides a DevOps-prepared 2008 or 2008 R2 environment and designates the test. It checks the claims RD-SS08-1 … RD-SS08-5 of the [digest](../../../research-data-gateway/digests/dialect-sql-server-2008.md#real-db-claims), listed for the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md). Every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards, and the removal is reported ([testing policy](../../arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).

## Notes

- Decision: 2026-12-14 (Decision Y11, architect; divergence from the E15 refinement). One shared SQL Server TLS hint, as in [01](../01-connections.md#sql-server-2008-decision-n1-2026-12-14) and the 2008 Connect story; the driver matrix is SqlClient 8.0.0 × `Encrypt=Mandatory|Optional` × `TrustServerCertificate=true|false`, with 7.1.x and 6.1.x only when 8.0.0 fails (claim RD-SS08-1).
- Decision: 2026-12-14 (Decision Y10, user). Until this pack's Connect story ships, a major-10 server answers `server-version-unsupported` from the 2012+ pack.
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). SQL Server 2008 / 2008 R2 moved to the product roadmap (Decision Z3) at position 5; a roadmap banner was added under the title and the plan-slot line now states the roadmap position. The design content is unchanged and binds no release-1 slice.
