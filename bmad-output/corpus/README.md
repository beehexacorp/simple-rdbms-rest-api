# HexaSync template SQL corpus

These fixtures capture SQL authored in the HexaSync templates repository at commit `0b2e81064f45d2df523755f8abadfed0aff2c312`. Use them to measure dialect coverage and identify new conformance cases. The [conformance protocol](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/adapter-conformance.md) points to pinned goldens and public acceptance gates. The [injection technique corpus](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/sql-injections/README.md) owns the separate research case labels.

| Dialect | Distinct samples | Source locations | Evidence |
|---|---:|---:|---|
| [PostgreSQL](postgresql/manifest.jsonl) | 5,305 | 8,714 | 1,696 static samples parsed offline with libpg_query 18.6. Six static samples were rejected and are retained for review. 3,603 require provider or profile rendering. |
| [SAP SQL Anywhere](sql-anywhere/manifest.jsonl) | 10 | 10 | One integration explicitly selects `SQL_ANYWHERE`. Four fixtures are archived raw query templates. Six are authored test commands derived from the entity request form using synthetic pagination and the declared table and order. |
| [SQL Server](sql-server/manifest.jsonl) | 60 | 90 | SQL steps resolve to a declared MSSQL provider or match the identical source SQL in those profiles. |
| [MySQL](mysql/manifest.jsonl) | 1 | 6 | An explicit database selector identifies the dialect. The sample requires rendering before parser qualification. |

Product names alone do not assign a SQL dialect.

## Read a fixture

Each dialect's `set-NN.sql` files group sanitized samples by an anonymous source set; file names and the manifest carry no project, customer or repository path names. For each manifest row, take exactly `lengthBytes` from the file at `startByte` and decode as UTF-8. Verify its SHA-256 before using it. `sources` records only the kind of template field (`fieldKind`, such as `pullers` or `transformations`) and the dialect evidence; source paths, line numbers and field paths are removed. Several sources can map to the same bytes. SQL comments marking shard boundaries exist outside the recorded ranges. Pass each slice separately to the analyzer.

| Manifest field | Test use |
|---|---|
| `sourceFormat=server_sql` | Pass the PostgreSQL slice directly to an offline parser. `postgresqlRootTags` is the ordered observed raw AST tag list. Null denotes a parser rejection in this category. |
| `sourceFormat=odbc_command` | Pass the sample as `odbc_command` to the SQL Anywhere frontend under its declared ODBC command-text profile. The corresponding source carries `derivation=entity_request_shape`. |
| `sourceFormat=provider_template` | Use for classify-and-withhold tests until the relevant provider transformation is qualified. Scriban, profile placeholders and named markers are source-level constructs. |
| `sourceFormat=unqualified_sql` | Use for syntax coverage exploration. The current SQL Server fixtures have a known product, with provider and version qualification pending. |
| `sources[*].dialectEvidence` | Explicit database selectors or known runtime contracts establish direction. Syntax cues, native parser acceptance and `hexasync_sql_candidate` are weaker classifications to review before making dialect claims. |

The scan represented all 16 tracked standalone SQL files. It covered SQL-bearing YAML including YAML backups, raw SQL in typed request bodies, JSON SQL fields, and SQL blocks in tracked Markdown. It recovered SQL block scalars from four malformed YAML files. It omitted credential-bearing request envelopes, connector settings, values, non-SQL template fields and unclassifiable dialects. The [collection gaps](collection-gaps.json) counts 77 unresolved candidates by reason and field kind. Detecting SQL in arbitrary prose or code-generated strings requires separate extraction.

Redaction replaces string values, comment contents, identifiable IDs, long numeric values and profile/template expressions while retaining their lexical roles where possible. Fixture bytes differ from the source. Parse result comparison for PostgreSQL checks ordered root kinds before and after redaction for static samples. A fixture can still contain writes and definitions. Use every sample as parser input only. A later test that involves an engine must use independently reviewed synthetic statements on disposable test data.

Run `python corpus/verify.py` from the feature folder to verify file coverage, IDs, digests and byte ranges.
