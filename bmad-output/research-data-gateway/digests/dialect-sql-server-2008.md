# Research digest — SQL Server 2008 / 2008 R2 dialect

**Answer first.** The `2008` variant of the `sqlserver` pack can emit exactly the same SQL as SQL Server 2012+. The [2012+ design](../../arch-data-gateway/detail-design/dialects/sql-server.md) already avoids every construct that SQL Server 2012 introduced, and every construct it does use exists in SQL Server 2008 and 2008 R2. Those constructs are:

- `TOP (n)` and `OUTPUT … INTO` a table variable;
- row constructors and `VALUES` derived tables;
- `UPDLOCK, SERIALIZABLE` hints;
- `sys.indexes.has_filter`;
- the `date`, `time`, `datetime2` and `datetimeoffset` types.

The real risks are not syntax but transport and support:

- **TLS 1.2:** it exists only from 2008 SP4 build 10.0.6547.0 and 2008 R2 SP3 build 10.50.6542.0.
- **Encryption cannot be turned off for the login:** `Encrypt=false` does not avoid TLS, because the login packet is always encrypted.
- **No driver support statement:** Microsoft does not state that SqlClient 8.0.0 supports 2008.
- **End of life:** both versions left extended support on 2019-07-09.

These claims wait for a DevOps-provided environment (RD-SS08-1 … RD-SS08-5).

This digest lists only the differences from the [2012+ digest](dialect-sql-server.md), whose claims C1–C22 apply unless a row below says otherwise. It feeds the [SQL Server 2008 / 2008 R2 dialect design](../../arch-data-gateway/detail-design/dialects/sql-server-2008.md) and the [dialect epic](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/epic-gw-dialect-sql-server-2008.md). Access date for every source: 2026-12-14.

## Sources

| ID | Source | Page date | Used for |
|---|---|---|---|
| T1 | [What's new in SQL Server 2008: programmability enhancements](https://learn.microsoft.com/en-us/previous-versions/sql/sql-server-2008/cc645577(v=sql.100)) | previous-versions archive | Features that exist from 2008 |
| T2 | [SQL Server 2012 programmability enhancements](https://learn.microsoft.com/en-us/previous-versions/sql/sql-server-2012/cc645577(v=sql.110)) (2012+ digest S20) | 2021-10-21 | Features that 2008 lacks |
| T3 | [KB3135244 TLS 1.2 support for Microsoft SQL Server](https://learn.microsoft.com/en-us/troubleshoot/sql/database-engine/connect/tls-1-2-support-microsoft-sql-server) | 2026-05-27 | TLS 1.2 builds, login encryption |
| T4 | [Microsoft SQL Server 2008 R2 lifecycle](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008-r2) | 2024-01-24 | End of support |
| T5 | [SqlClient 8.0.0 release notes](https://github.com/dotnet/SqlClient/blob/main/release-notes/8.0/8.0.0.md) (2012+ digest S2) | 2026-11-26 | Removed 2005 support; nothing stated for 2008 |
| T6 | [HASHBYTES](https://learn.microsoft.com/en-us/sql/t-sql/functions/hashbytes-transact-sql) (2012+ digest S12) | 2026-11-19 | `SHA2_256` is 2012+ |
| T7 | [Table value constructor](https://learn.microsoft.com/en-us/sql/t-sql/queries/table-value-constructor-transact-sql) (2012+ digest S11) | 2026-11-02 | Row constructors, applies to 2008+ |
| T8 | [sys.columns](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-columns-transact-sql) (2012+ digest S13) | 2026-10-19 | `generated_always_type` 2016+ |

## Claims

| ID | Claim | Source | Confidence |
|---|---|---|---|
| D1 | SQL Server 2008 introduced `MERGE`, row constructors (multi-row `INSERT … VALUES`), table-valued parameters, the `date`, `time`, `datetime2` and `datetimeoffset` types, `hierarchyid`, spatial types, filtered indexes and the compound assignment operators | T1 | High |
| D2 | `OFFSET`/`FETCH`, sequences (`NEXT VALUE FOR`), `THROW`, `PARSE`, `TRY_CONVERT`, `TRY_PARSE`, `IIF`, `CHOOSE`, `CONCAT`, `FORMAT`, `EOMONTH` and the `*FROMPARTS` functions are new in 2012, so 2008 rejects them. `TRY_CAST` arrived together with `TRY_CONVERT` in 2012 | T2 | High |
| D3 | `HASHBYTES('SHA2_256', …)` is 2012+; on 2008 only `MD2`, `MD4`, `MD5`, `SHA`, `SHA1` exist, with an 8,000-byte input limit. The gateway hashes the fingerprint rows in C#, so no variant is needed | T6 | High |
| D4 | TLS 1.2 support first shipped for 2008 SP4 in build 10.0.6547.0 (KB4057114 line) and for 2008 R2 SP3 in build 10.50.6542.0 (KB4057113 line). Builds 10.0.6543.0 and 10.50.6537.0 have an intermittent connection-termination problem (KB3146034). Earlier builds support only TLS 1.0 / 1.1 | T3 | High |
| D5 | "SQL Server encrypts the user name and password during authentication even when a secure communication channel isn't otherwise used." So a TLS handshake happens on every login, and `Encrypt=false` does not avoid a TLS-version mismatch | T3 | High |
| D6 | SQL Server 2008 R2 left mainstream support on 2014-07-08 and extended support on 2019-07-09 (Pacific time); paid Extended Security Updates ended 2022-07-12 (2023-07-11 on Azure only). SQL Server 2008 has the same extended end date | T4 | High (2008 R2), Medium (2008, from the same end-of-support programme) |
| D7 | SqlClient 8.0.0 removed SQL Server 2005 connectivity and does not mention 2008. Microsoft publishes no support statement for SqlClient with 2008; whether the handshake works is unverified | T5 | Medium |
| D8 | Linux distributions commonly set the OpenSSL minimum protocol to TLS 1.2. A gateway container on Linux then cannot reach a 2008 server that lacks the D4 builds, even with `Encrypt=false` (D5) | T3 and distribution OpenSSL defaults | Medium (depends on the image's OpenSSL policy; real DB) |
| D9 | Row constructors are limited to 1,000 rows in `INSERT … VALUES`; a `VALUES` derived table has no row limit. Both apply to 2008 and later | T7 | High |
| D10 | `sys.columns.generated_always_type` and `is_hidden` exist from 2016, so the 2008 catalog uses `columns.sql` (major < 13), as 2012 and 2014 do. `sys.indexes.has_filter` and `is_hypothetical` exist on 2008 (filtered indexes are a 2008 feature, D1) | T8, T1 | High |
| D11 | The parameter limit (2,100 per procedure, so 2,098 per `sp_executesql` command) and the error numbers of the 2012+ error map are the same on 2008 | 2012+ digest C9, C21 | Medium (real DB) |
| D12 | `json` (2025) and `vector` (2025) do not exist on 2008, so analyze never sees them | 2012+ digest C20 | High |

## Syntax per area — 2008 against 2012+

| Area | 2008 / 2008 R2 | Same as 2012+ | Claim |
|---|---|---|---|
| Identifier quoting and case | `[x]` | Yes | — |
| Parameter style and binding | `@p0`, 2,098 parameters | Yes | D11 |
| Page clause | `TOP (n)` | Yes | D2 |
| Keyset seek | OR-expanded with leading bound | Yes | — |
| NULL ordering | lowest; `CASE` sort key | Yes | — |
| LIKE escaping | `ESCAPE '\'` | Yes | — |
| Catalog queries | `columns.sql` (major < 13) | Yes (same file as 2012 and 2014) | D10 |
| Native type → snapshot type | No `json`, no `vector` | Subset | D12 |
| Insert, update, delete, returned rows | `OUTPUT … INTO @out`; derived-table `VALUES` above 1,000 rows | Yes | D1, D9 |
| Upsert | `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` + `INSERT … SELECT … WHERE NOT EXISTS` | Yes (`MERGE` exists on 2008 but is not used) | D1 |
| Transactions and timeout | Same | Yes | — |
| Error codes | Same numbers | Yes | D11 |
| Connect | TLS 1.2 builds; login always encrypted; no driver statement | Differs | D4, D5, D7, D8 |

## Decisions taken from the evidence

| Decision | Evidence |
|---|---|
| `SqlServerSyntax.V2008` returns the same strings as `V2012Plus`; a parity test reruns every 2012+ golden with a `10.50.6000.34` `ServerInfo` | D1, D2, D9, D10 |
| A disallowed-token guard fails the build when any generated statement for either generation contains a 2012-only token | D2 |
| `disallowedFunctions` of the 2008 `Capabilities` lists the 2012-only keywords and functions, for consumers such as the MCP SQL validator | D2 |
| `supportsOffsetFetch=false`, `supportsSequences=false`, `serverNotice=end-of-support` | D2, D6 |
| The Connect TLS hint names the D4 builds and says that `Encrypt=false` does not help | D4, D5 |
| No fallback driver is chosen until a designated real-DB test fails | D7 |

## Open questions

| Question | Status | Answer |
|---|---|---|
| Which parts of the SQL Server 2012+ compiler are reused unchanged and how `disallowedFunctions` is enforced in goldens | Answered | All of it; a token guard over every golden plus a parity test (decisions above) |
| Fingerprint query without `CONCAT` and `SHA2_256` | Answered | The 2012+ fingerprint query already uses neither; rows are hashed in C# (D3) |
| SqlClient 8.0.0 handshake on 2008 | Open, real DB | RD-SS08-1, RD-SS08-2 |

## Real-DB claims

Opt-in `[Trait("Category","RealDb")]`; each runs only when the user provides a DevOps-prepared SQL Server 2008 or 2008 R2 environment and designates the test. Every object the test creates is removed and the removal is reported.

| ID | Claim |
|---|---|
| RD-SS08-1 | SqlClient 8.0.0 on Linux connects to 2008 R2 SP3 at build 10.50.6542.0 or later, with a trusted certificate and `Encrypt=Mandatory`. `DetectAsync` reports major 10 and `serverGeneration=2008` |
| RD-SS08-2 | Against a build earlier than D4, connecting fails with `connect-tls-failed` and the TLS hint, both with `Encrypt=Mandatory` and with `Encrypt=Optional` |
| RD-SS08-3 | `tables.sql`, `columns.sql`, `keys.sql`, `foreign-keys.sql` and `fingerprint.sql` run unchanged on 2008 and return the created schema |
| RD-SS08-4 | The `OUTPUT … INTO @out` insert, update, delete and upsert forms run unchanged on 2008, including on a table with an `AFTER` trigger |
| RD-SS08-5 | The errors 2627, 547, 515, 208 and 8152 keep their numbers on 2008 |
