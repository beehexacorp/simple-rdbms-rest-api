# Data gateway sprint plan — build waves, blockers and critical path

**Answer first.** The board for the [data gateway initiative](initiative-data-gateway.md) has 23 build waves holding 69 of its 74 entries. Wave 1 is the one story that `tickets.py next` offers as ready to start now: E01 story 1, "Operators open the console through the BFF and see gateway health". Each later wave holds the entries that become ready once every earlier wave is done. No scheduled entry is `refined: false`: story 7.2 (the OData key writes) was refined after Decision Y12 settled its `PUT` status question. The critical path is 23 entries long, from E01 story 1 to the SQL Server 2008 Write SQL story, and every entry on it is refined. Decisions Y1–Y10 and Y12 of 2026-12-14 closed the open questions that gated stories (no confirmation gates, OData conditional headers, the OData write-limit error body, create idempotency, validator order and codes, GraphQL directives, the policy form, the stored connection string, major-10 SQL Server and the OData `PUT` status). The real-database claims spike and the four Oracle placeholders are not scheduled. This plan holds no dates, effort estimates or capacity.

This sprint plan is a derived view, not a BMAD artifact: in BMAD v7 the build order is the `tickets.toml` order plus `after`, and the board is `tickets.py next` and `tickets.py status`; regenerate this file from `tickets.py status` after any ticket change.

## Source and method

Every row comes from the ticket script, `tickets.py`, on the repo store; nothing here is estimated by hand.

| Step | Command | What it gives |
| --- | --- | --- |
| Board state | `tickets.py status initiative-data-gateway` | Entries, titles, `after`, `refined`, the longest remaining chain; no `unpinned_after`, `undeclared_after` or `order_conflict` |
| Ready now | `tickets.py next initiative-data-gateway` | Wave 1: the `ready_to_start` row |
| Later waves | `/tmp/plan-tools/waves.py` | On a scratch copy of the tree, marks each wave done and asks `next` again; wave n is what `next` then offers, including `refined: false` entries whose prerequisites are done (the Oracle placeholders excluded) |

`After` names prerequisites as `<epic id>.<entry id>`: `3.1` is E03 story 1.

```mermaid
flowchart LR
  S["tickets.py status"] --> N["tickets.py next: wave 1 ready to start"]
  N --> M["waves.py marks the wave done on a scratch copy"]
  M --> N2["tickets.py next: next wave"]
  N2 -->|"entries left"| M
  N2 -->|"nothing ready"| E["Left: gated spike and Oracle placeholders"]
```

## Waves at a glance

| Wave | Entries | Blocked on an open question | Entries in the wave |
| --- | --- | --- | --- |
| 1 | 1 | — | 1.1 |
| 2 | 2 | — | 1.2, 3.1 |
| 3 | 3 | — | 2.1, 3.2, 3.3 |
| 4 | 4 | — | 2.2, 2.4, 3.4, 3.5 |
| 5 | 3 | — | 2.3, 3.6, 5.6 |
| 6 | 2 | — | 3.7, 5.7 |
| 7 | 1 | — | 3.8 |
| 8 | 1 | — | 4.1 |
| 9 | 2 | — | 4.2, 9.6 |
| 10 | 6 | — | 4.5, 4.3, 4.4, 5.3, 8.1, 10.6 |
| 11 | 5 | — | 4.6, 5.5, 8.4, 8.5, 11.6 |
| 12 | 2 | — | 5.4, 12.6 |
| 13 | 3 | — | 5.2, 5.8, 13.6 |
| 14 | 5 | — | 5.9, 6.2, 8.2, 9.1, 14.6 |
| 15 | 4 | — | 6.3, 7.1, 10.1, 15.6 |
| 16 | 4 | — | 6.4, 6.5, 9.7, 11.1 |
| 17 | 5 | — | 6.6, 7.2, 9.8, 10.7, 12.1 |
| 18 | 5 | — | 7.4, 8.3, 10.8, 11.7, 13.1 |
| 19 | 3 | — | 11.8, 12.7, 14.1 |
| 20 | 3 | — | 12.8, 13.7, 15.1 |
| 21 | 2 | — | 13.8, 14.7 |
| 22 | 2 | — | 14.8, 15.7 |
| 23 | 1 | — | 15.8 |
| **Total** | **69** | **0** | |

## Waves in build order

`Refined` is the entry's `refined` flag. Every scheduled entry is `refined: true`.

### Wave 1 — ready to start now

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E01 R1 Console shell and BFF | 1.1 | [Operators open the console through the BFF and see gateway health](tickets/epic-gw-r1-console-shell/tickets/story-open-console-through-bff-and-see-gateway-health.md) | — | true | on the critical path |

### Wave 2 — ready once wave 1 is done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E01 R1 Console shell and BFF | 1.2 | [Operators navigate every planned page under the system-mode bar](tickets/epic-gw-r1-console-shell/tickets/story-navigate-every-planned-page-under-system-mode-bar.md) | 1.1 | true |  |
| E03 Core pipeline | 3.1 | [Define the neutral pipeline contracts, QueryIR and the dialect registry](tickets/epic-gw-core-pipeline/tickets/story-define-neutral-contracts-and-registry.md) | 1.1 | true | on the critical path |

### Wave 3 — ready once waves 1–2 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E02 R2 System store | 2.1 | [Start with zero config on a SQLite system store](tickets/epic-gw-r2-system-store/tickets/story-start-with-zero-config.md) | 1.1, 1.2 | true |  |
| E03 Core pipeline | 3.2 | [Validate QueryIR against the snapshot, policy and capabilities](tickets/epic-gw-core-pipeline/tickets/story-validate-queryir.md) | 3.1 | true | on the critical path |
| E03 Core pipeline | 3.3 | [Translate GraphQL requests into QueryIR](tickets/epic-gw-core-pipeline/tickets/story-translate-graphql-to-queryir.md) | 3.1 | true |  |

### Wave 4 — ready once waves 1–3 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E02 R2 System store | 2.2 | [Protect secrets with a machine-bound key ring](tickets/epic-gw-r2-system-store/tickets/story-protect-secrets-with-key-ring.md) | 2.1 | true |  |
| E02 R2 System store | 2.4 | [Read and change system mode and settings](tickets/epic-gw-r2-system-store/tickets/story-manage-system-mode-and-settings.md) | 2.1, 1.2 | true |  |
| E03 Core pipeline | 3.4 | [Translate OData requests into QueryIR](tickets/epic-gw-core-pipeline/tickets/story-translate-odata-to-queryir.md) | 3.1, 3.3 | true |  |
| E03 Core pipeline | 3.5 | [Generate read SQL in the base SqlGenerator](tickets/epic-gw-core-pipeline/tickets/story-generate-read-sql.md) | 3.1, 3.2 | true | on the critical path |

### Wave 5 — ready once waves 1–4 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E02 R2 System store | 2.3 | [Configure the system store from the setup wizard](tickets/epic-gw-r2-system-store/tickets/story-switch-system-store.md) | 2.1, 2.2 | true |  |
| E03 Core pipeline | 3.6 | [Generate write and upsert SQL in the base SqlGenerator](tickets/epic-gw-core-pipeline/tickets/story-generate-write-sql.md) | 3.3, 3.5 | true | on the critical path |
| E05 R4 Schema and monitoring | 5.6 | [Operators see the background jobs run on schedule](tickets/epic-gw-r4-schema-and-monitoring/tickets/story-operators-see-the-background-jobs-run-on-schedule.md) | 2.1, 2.4 | true |  |

### Wave 6 — ready once waves 1–5 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E03 Core pipeline | 3.7 | [Execute compiled commands in the CommandExecutor](tickets/epic-gw-core-pipeline/tickets/story-execute-compiled-commands.md) | 3.5, 3.6 | true | on the critical path |
| E05 R4 Schema and monitoring | 5.7 | [Operators edit, enable, disable and run background jobs now](tickets/epic-gw-r4-schema-and-monitoring/tickets/story-operators-edit-enable-disable-and-run-background-jobs-now.md) | 5.6 | true |  |

### Wave 7 — ready once waves 1–6 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E03 Core pipeline | 3.8 | [Run GraphQL and OData end to end through a fake dialect pack](tickets/epic-gw-core-pipeline/tickets/story-run-pipeline-end-to-end-with-fake-pack.md) | 3.2, 3.3, 3.4, 3.6, 3.7 | true | on the critical path |

### Wave 8 — ready once waves 1–7 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E04 R3 Connections | 4.1 | [Developers test a connection string from the Connect sheet](tickets/epic-gw-r3-connections/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md) | 1.2, 3.1, 3.7, 3.8 | true | on the critical path |

### Wave 9 — ready once waves 1–8 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E04 R3 Connections | 4.2 | [Developers save a tested connection from the stepper and see it listed](tickets/epic-gw-r3-connections/tickets/story-developers-save-a-tested-connection-from-the-stepper-and-see-it-listed.md) | 4.1, 2.2, 2.4 | true | on the critical path |
| E09 Firebird pack | 9.6 | [Connect to Firebird](tickets/epic-gw-dialect-firebird/tickets/story-connect-firebird.md) | 3.1, 3.7, 4.1 | true |  |

### Wave 10 — ready once waves 1–9 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E04 R3 Connections | 4.5 | [Developers view, edit, retest and delete a connection](tickets/epic-gw-r3-connections/tickets/story-developers-view-edit-retest-and-delete-a-connection.md) | 4.2 | true |  |
| E04 R3 Connections | 4.3 | [Developers set a connection's environment and policy](tickets/epic-gw-r3-connections/tickets/story-developers-set-a-connections-environment-and-policy.md) | 4.2 | true |  |
| E04 R3 Connections | 4.4 | [Developers find connections by search, filter and cursor pages](tickets/epic-gw-r3-connections/tickets/story-developers-find-connections-by-search-filter-and-cursor-pages.md) | 4.2 | true |  |
| E05 R4 Schema and monitoring | 5.3 | [Developers analyze a connection from the Connect stepper](tickets/epic-gw-r4-schema-and-monitoring/tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md) | 4.2, 2.4, 3.1 | true | on the critical path |
| E08 R7 MCP and remaining | 8.1 | [Issue and revoke MCP API keys](tickets/epic-gw-r7-mcp-and-remaining/tickets/story-issue-and-revoke-mcp-keys.md) | 2.1, 2.4, 4.2 | true |  |
| E10 SAP SQL Anywhere pack | 10.6 | [Connect to SAP SQL Anywhere](tickets/epic-gw-dialect-sql-anywhere/tickets/story-connect-sql-anywhere.md) | 3.1, 3.7, 4.1, 9.6 | true |  |

### Wave 11 — ready once waves 1–10 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E04 R3 Connections | 4.6 | [Developers recover connections after a key mismatch](tickets/epic-gw-r3-connections/tickets/story-developers-recover-connections-after-a-key-mismatch.md) | 4.5 | true |  |
| E05 R4 Schema and monitoring | 5.5 | [Developers browse the analyzed schema in the Schema explorer](tickets/epic-gw-r4-schema-and-monitoring/tickets/story-developers-browse-the-analyzed-schema-in-the-schema-explorer.md) | 5.3 | true | on the critical path |
| E08 R7 MCP and remaining | 8.4 | [Install the MCP server from the console](tickets/epic-gw-r7-mcp-and-remaining/tickets/story-mcp-install-page.md) | 8.1, 1.2, 2.4 | true |  |
| E08 R7 MCP and remaining | 8.5 | [Verify flagged system store providers](tickets/epic-gw-r7-mcp-and-remaining/tickets/story-verify-flagged-store-providers.md) | 8.1, 2.1, 4.2, 5.3, 5.6 | true |  |
| E11 PostgreSQL pack | 11.6 | [Connect to PostgreSQL](tickets/epic-gw-dialect-postgresql/tickets/story-connect-postgresql.md) | 3.1, 3.7, 4.1, 10.6 | true |  |

### Wave 12 — ready once waves 1–11 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E05 R4 Schema and monitoring | 5.4 | [Developers annotate tables and columns in the Schema explorer](tickets/epic-gw-r4-schema-and-monitoring/tickets/story-developers-annotate-tables-and-columns-in-the-schema-explorer.md) | 5.5 | true | on the critical path |
| E12 MySQL pack | 12.6 | [Connect to MySQL](tickets/epic-gw-dialect-mysql/tickets/story-connect-mysql.md) | 3.1, 3.7, 4.1, 11.6 | true |  |

### Wave 13 — ready once waves 1–12 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E05 R4 Schema and monitoring | 5.2 | [Developers read the generated GraphQL SDL and OData $metadata](tickets/epic-gw-r4-schema-and-monitoring/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) | 5.4, 3.2, 3.3, 3.4, 3.5, 3.6, 3.8 | true | on the critical path |
| E05 R4 Schema and monitoring | 5.8 | [Operators watch connection health on the Connections monitor](tickets/epic-gw-r4-schema-and-monitoring/tickets/story-operators-watch-connection-health-on-the-connections-monitor.md) | 5.4, 5.7, 3.1, 4.4, 4.5, 4.6 | true |  |
| E13 MariaDB pack | 13.6 | [Connect to MariaDB](tickets/epic-gw-dialect-mariadb/tickets/story-connect-mariadb.md) | 3.1, 3.7, 4.1, 12.6 | true |  |

### Wave 14 — ready once waves 1–13 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E05 R4 Schema and monitoring | 5.9 | [Operators see schema drift and stalled analyze runs](tickets/epic-gw-r4-schema-and-monitoring/tickets/story-operators-see-schema-drift-and-stalled-analyze-runs.md) | 5.3, 5.7, 5.8 | true |  |
| E06 R5 Query | 6.2 | [Read a table page through /graphql](tickets/epic-gw-r5-query/tickets/story-read-through-graphql.md) | 3.3, 3.5, 3.7, 3.8, 5.2 | true | on the critical path |
| E08 R7 MCP and remaining | 8.2 | [Learn, validate and annotate through MCP tools](tickets/epic-gw-r7-mcp-and-remaining/tickets/story-mcp-learn-validate-annotate.md) | 8.1, 5.2, 5.4 | true |  |
| E09 Firebird pack | 9.1 | [Analyze Firebird](tickets/epic-gw-dialect-firebird/tickets/story-analyze-firebird.md) | 9.6, 5.3, 5.2 | true |  |
| E14 SQL Server 2012+ pack | 14.6 | [Connect to SQL Server 2012 and later](tickets/epic-gw-dialect-sql-server/tickets/story-connect-sql-server.md) | 3.1, 3.7, 4.1, 13.6 | true |  |

### Wave 15 — ready once waves 1–14 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E06 R5 Query | 6.3 | [Page with signed keyset cursors](tickets/epic-gw-r5-query/tickets/story-page-with-keyset-cursors.md) | 6.2 | true | on the critical path |
| E07 R6 Mutations | 7.1 | [Create, update, delete and upsert rows through /graphql](tickets/epic-gw-r6-mutations/tickets/story-graphql-create-update-delete.md) | 3.2, 3.3, 3.6, 3.7, 3.8, 6.2 | true |  |
| E10 SAP SQL Anywhere pack | 10.1 | [Analyze SAP SQL Anywhere](tickets/epic-gw-dialect-sql-anywhere/tickets/story-analyze-sql-anywhere.md) | 10.6, 5.3, 5.2, 9.1 | true |  |
| E15 SQL Server 2008 pack | 15.6 | [Connect to SQL Server 2008 and 2008 R2](tickets/epic-gw-dialect-sql-server-2008/tickets/story-connect-sql-server-2008.md) | 3.1, 3.7, 4.1, 14.6 | true |  |

### Wave 16 — ready once waves 1–15 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E06 R5 Query | 6.4 | [GraphQL playground in the console](tickets/epic-gw-r5-query/tickets/story-graphql-playground.md) | 6.2, 6.3, 1.2, 2.4, 4.3, 5.2 | true |  |
| E06 R5 Query | 6.5 | [Read and page through OData](tickets/epic-gw-r5-query/tickets/story-read-through-odata.md) | 6.3, 3.4, 5.2 | true |  |
| E09 Firebird pack | 9.7 | [Read SQL for Firebird](tickets/epic-gw-dialect-firebird/tickets/story-read-sql-firebird.md) | 9.1, 3.5, 3.8, 6.3 | true | on the critical path |
| E11 PostgreSQL pack | 11.1 | [Analyze PostgreSQL](tickets/epic-gw-dialect-postgresql/tickets/story-analyze-postgresql.md) | 11.6, 5.3, 5.2, 10.1 | true |  |

### Wave 17 — ready once waves 1–16 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E06 R5 Query | 6.6 | [OData mode in the playground](tickets/epic-gw-r5-query/tickets/story-odata-playground.md) | 6.4, 6.5 | true |  |
| E07 R6 Mutations | 7.2 | [Write rows by key through /odata (POST, PATCH, PUT, DELETE)](tickets/epic-gw-r6-mutations/tickets/story-odata-key-writes.md) | 3.4, 3.6, 3.7, 3.8, 6.5 | true |  |
| E09 Firebird pack | 9.8 | [Write SQL and errors for Firebird](tickets/epic-gw-dialect-firebird/tickets/story-write-sql-firebird.md) | 9.7, 3.6, 3.7 | true |  |
| E10 SAP SQL Anywhere pack | 10.7 | [Read SQL for SAP SQL Anywhere](tickets/epic-gw-dialect-sql-anywhere/tickets/story-read-sql-sql-anywhere.md) | 10.1, 3.5, 3.8, 6.3, 9.7 | true | on the critical path |
| E12 MySQL pack | 12.1 | [Analyze MySQL](tickets/epic-gw-dialect-mysql/tickets/story-analyze-mysql.md) | 12.6, 5.3, 5.2, 11.1 | true |  |

### Wave 18 — ready once waves 1–17 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E07 R6 Mutations | 7.4 | [Run mutations and OData writes from the playground](tickets/epic-gw-r6-mutations/tickets/story-run-mutations-and-odata-writes-from-the-playground.md) | 7.1, 7.2, 6.4, 6.6 | true |  |
| E08 R7 MCP and remaining | 8.3 | [Execute reads and mutations through MCP under the system mode rule](tickets/epic-gw-r7-mcp-and-remaining/tickets/story-mcp-execute-under-system-mode.md) | 8.2, 7.1, 7.2, 2.4, 4.3 | true |  |
| E10 SAP SQL Anywhere pack | 10.8 | [Write SQL and errors for SAP SQL Anywhere](tickets/epic-gw-dialect-sql-anywhere/tickets/story-write-sql-sql-anywhere.md) | 10.7, 3.6, 3.7, 9.8 | true |  |
| E11 PostgreSQL pack | 11.7 | [Read SQL for PostgreSQL](tickets/epic-gw-dialect-postgresql/tickets/story-read-sql-postgresql.md) | 11.1, 3.5, 3.8, 6.3, 10.7 | true | on the critical path |
| E13 MariaDB pack | 13.1 | [Analyze MariaDB](tickets/epic-gw-dialect-mariadb/tickets/story-analyze-mariadb.md) | 13.6, 5.3, 5.2, 12.1 | true |  |

### Wave 19 — ready once waves 1–18 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E11 PostgreSQL pack | 11.8 | [Write SQL and errors for PostgreSQL](tickets/epic-gw-dialect-postgresql/tickets/story-write-sql-postgresql.md) | 11.7, 3.6, 3.7, 10.8 | true |  |
| E12 MySQL pack | 12.7 | [Read SQL for MySQL](tickets/epic-gw-dialect-mysql/tickets/story-read-sql-mysql.md) | 12.1, 3.5, 3.8, 6.3, 11.7 | true | on the critical path |
| E14 SQL Server 2012+ pack | 14.1 | [Analyze SQL Server 2012+](tickets/epic-gw-dialect-sql-server/tickets/story-analyze-sql-server.md) | 14.6, 5.3, 5.2, 13.1 | true |  |

### Wave 20 — ready once waves 1–19 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E12 MySQL pack | 12.8 | [Write SQL and errors for MySQL](tickets/epic-gw-dialect-mysql/tickets/story-write-sql-mysql.md) | 12.7, 3.6, 3.7, 11.8 | true |  |
| E13 MariaDB pack | 13.7 | [Read SQL for MariaDB](tickets/epic-gw-dialect-mariadb/tickets/story-read-sql-mariadb.md) | 13.1, 3.5, 3.8, 6.3, 12.7 | true | on the critical path |
| E15 SQL Server 2008 pack | 15.1 | [Analyze SQL Server 2008 / 2008 R2](tickets/epic-gw-dialect-sql-server-2008/tickets/story-analyze-sql-server-2008.md) | 15.6, 5.3, 5.2, 14.1 | true |  |

### Wave 21 — ready once waves 1–20 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E13 MariaDB pack | 13.8 | [Write SQL and errors for MariaDB](tickets/epic-gw-dialect-mariadb/tickets/story-write-sql-mariadb.md) | 13.7, 3.6, 3.7, 12.8 | true |  |
| E14 SQL Server 2012+ pack | 14.7 | [Read SQL for SQL Server 2012+](tickets/epic-gw-dialect-sql-server/tickets/story-read-sql-sql-server.md) | 14.1, 3.5, 3.8, 6.3, 13.7 | true | on the critical path |

### Wave 22 — ready once waves 1–21 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E14 SQL Server 2012+ pack | 14.8 | [Write SQL and errors for SQL Server 2012+](tickets/epic-gw-dialect-sql-server/tickets/story-write-sql-sql-server.md) | 14.7, 3.6, 3.7, 13.8 | true |  |
| E15 SQL Server 2008 pack | 15.7 | [Read SQL for SQL Server 2008 / 2008 R2](tickets/epic-gw-dialect-sql-server-2008/tickets/story-read-sql-sql-server-2008.md) | 15.1, 3.5, 3.8, 6.3, 14.7 | true | on the critical path |

### Wave 23 — ready once waves 1–22 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| E15 SQL Server 2008 pack | 15.8 | [Write SQL and errors for SQL Server 2008 / 2008 R2](tickets/epic-gw-dialect-sql-server-2008/tickets/story-write-sql-sql-server-2008.md) | 15.7, 3.6, 3.7, 14.8 | true | on the critical path |

## Open questions

No scheduled story is `refined: false`, so no open question blocks a wave. These open questions leave their stories `refined: true` and startable:

| Open question | Where it is recorded | Stories it may change |
| --- | --- | --- |
| Are OData `$count` and key-addressed GET in R5 scope? Design 04 and story 5 hold both; REQ-05 and the PRD E06 entry do not name them. Owner: user. | [E06 R5 Query, Notes](tickets/epic-gw-r5-query/epic-gw-r5-query.md#notes) | 6.5 (`refined: true`, startable) |
| Without `SET NOCOUNT ON`, a no-return write on a SQL Server table with triggers can report more rows than it changed. Non-blocking; no acceptance row depends on it. | [14.8 Write SQL and errors for SQL Server, Notes](tickets/epic-gw-dialect-sql-server/tickets/story-write-sql-sql-server.md#notes) | 14.8 (`refined: true`, startable) |
| OQ-2 first-release cut, OQ-3 least-sure epic, OQ-4 other Linux engines, OQ-7 OKR counter-checks. Owner: user. | [Initiative Notes](initiative-data-gateway.md#notes); [PRD deferred decisions](../prd-data-gateway/prd-data-gateway.md#deferred-decisions-and-risks) | None directly |

Closed on 2026-12-14 and removed from this list: the validator error semantics (core 3.2, Decisions Y5 and Y6), the GraphQL directives (core 3.3, Y7), create idempotency (7.1 and 7.2, Y4), OData conditional headers (7.2, Y2), the OData `write-limit-exceeded` body (7.2, Y3), the playground preflight and Dry run re-check (7.4, Y1), the OData `PUT` status (7.2, Y12: every successful `PUT` and `POST` answers 201), the console policy form (S1, Y8), the stored connection string (S2, Y9) and the major-10 SQL Server answer (14.6, Y10).

## Critical path

The longest remaining chain from `tickets.py status` has 23 entries; it sets the minimum number of waves. Every entry on it is `refined: true`, so no open question gates the path.

| Step | Entry | Epic | Title | Refined |
| --- | --- | --- | --- | --- |
| 1 | 1.1 | E01 R1 Console shell and BFF | Operators open the console through the BFF and see gateway health | true |
| 2 | 3.1 | E03 Core pipeline | Define the neutral pipeline contracts, QueryIR and the dialect registry | true |
| 3 | 3.2 | E03 Core pipeline | Validate QueryIR against the snapshot, policy and capabilities | true |
| 4 | 3.5 | E03 Core pipeline | Generate read SQL in the base SqlGenerator | true |
| 5 | 3.6 | E03 Core pipeline | Generate write and upsert SQL in the base SqlGenerator | true |
| 6 | 3.7 | E03 Core pipeline | Execute compiled commands in the CommandExecutor | true |
| 7 | 3.8 | E03 Core pipeline | Run GraphQL and OData end to end through a fake dialect pack | true |
| 8 | 4.1 | E04 R3 Connections | Developers test a connection string from the Connect sheet | true |
| 9 | 4.2 | E04 R3 Connections | Developers save a tested connection from the stepper and see it listed | true |
| 10 | 5.3 | E05 R4 Schema and monitoring | Developers analyze a connection from the Connect stepper | true |
| 11 | 5.5 | E05 R4 Schema and monitoring | Developers browse the analyzed schema in the Schema explorer | true |
| 12 | 5.4 | E05 R4 Schema and monitoring | Developers annotate tables and columns in the Schema explorer | true |
| 13 | 5.2 | E05 R4 Schema and monitoring | Developers read the generated GraphQL SDL and OData $metadata | true |
| 14 | 6.2 | E06 R5 Query | Read a table page through /graphql | true |
| 15 | 6.3 | E06 R5 Query | Page with signed keyset cursors | true |
| 16 | 9.7 | E09 Firebird pack | Read SQL for Firebird | true |
| 17 | 10.7 | E10 SAP SQL Anywhere pack | Read SQL for SAP SQL Anywhere | true |
| 18 | 11.7 | E11 PostgreSQL pack | Read SQL for PostgreSQL | true |
| 19 | 12.7 | E12 MySQL pack | Read SQL for MySQL | true |
| 20 | 13.7 | E13 MariaDB pack | Read SQL for MariaDB | true |
| 21 | 14.7 | E14 SQL Server 2012+ pack | Read SQL for SQL Server 2012+ | true |
| 22 | 15.7 | E15 SQL Server 2008 pack | Read SQL for SQL Server 2008 / 2008 R2 | true |
| 23 | 15.8 | E15 SQL Server 2008 pack | Write SQL and errors for SQL Server 2008 / 2008 R2 | true |

```mermaid
flowchart LR
  n1_1["1.1 R1 Console shell and BFF"]
  n3_1["3.1 Core pipeline"]
  n3_2["3.2 Core pipeline"]
  n3_5["3.5 Core pipeline"]
  n3_6["3.6 Core pipeline"]
  n3_7["3.7 Core pipeline"]
  n3_8["3.8 Core pipeline"]
  n4_1["4.1 R3 Connections"]
  n4_2["4.2 R3 Connections"]
  n5_3["5.3 R4 Schema and monitoring"]
  n5_5["5.5 R4 Schema and monitoring"]
  n5_4["5.4 R4 Schema and monitoring"]
  n5_2["5.2 R4 Schema and monitoring"]
  n6_2["6.2 R5 Query"]
  n6_3["6.3 R5 Query"]
  n9_7["9.7 Firebird pack"]
  n10_7["10.7 SAP SQL Anywhere pack"]
  n11_7["11.7 PostgreSQL pack"]
  n12_7["12.7 MySQL pack"]
  n13_7["13.7 MariaDB pack"]
  n14_7["14.7 SQL Server 2012+ pack"]
  n15_7["15.7 SQL Server 2008 pack"]
  n15_8["15.8 SQL Server 2008 pack"]
  n1_1 --> n3_1 --> n3_2 --> n3_5 --> n3_6 --> n3_7 --> n3_8 --> n4_1 --> n4_2 --> n5_3 --> n5_5 --> n5_4 --> n5_2 --> n6_2 --> n6_3 --> n9_7 --> n10_7 --> n11_7 --> n12_7 --> n13_7 --> n14_7 --> n15_7 --> n15_8
```

## Not scheduled

| Entry | Epic | Title | Why `next` does not offer it now |
| --- | --- | --- | --- |
| 8.6 | E08 R7 MCP and remaining | [Real-DB claims list: which claims hold on DevOps-provided databases?](tickets/epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md) | It carries an `Unknown:` line: it runs only when the user provides a DevOps-prepared database and designates the claims (Decisions O2 and N5). |
| 16.1 | E16 Oracle placeholder | [Analyze Oracle](tickets/epic-gw-dialect-oracle/tickets/story-analyze-oracle.md) | Oracle placeholder: ignored until the user brings Oracle back (Decision O1, PRD OQ-5); `refined: false`, with an `Unknown:` line. |
| 16.7 | E16 Oracle placeholder | [Read SQL for Oracle](tickets/epic-gw-dialect-oracle/tickets/story-read-sql-oracle.md) | Oracle placeholder: ignored until the user brings Oracle back (Decision O1, PRD OQ-5); `refined: false`, with an `Unknown:` line. |
| 16.8 | E16 Oracle placeholder | [Write SQL and errors for Oracle](tickets/epic-gw-dialect-oracle/tickets/story-write-sql-oracle.md) | Oracle placeholder: ignored until the user brings Oracle back (Decision O1, PRD OQ-5); `refined: false`, with an `Unknown:` line. |
| 16.6 | E16 Oracle placeholder | [Connect to Oracle](tickets/epic-gw-dialect-oracle/tickets/story-connect-oracle.md) | Oracle placeholder: ignored until the user brings Oracle back (Decision O1, PRD OQ-5); `refined: false`, with an `Unknown:` line. It waits on 3.1, 3.7 and 4.1; once they are done, `next` lists it under `ready_to_refine`, where refining starts with its `Unknown:` question. |

## Next step

Start wave 1: E01 story 1, [Operators open the console through the BFF and see gateway health](tickets/epic-gw-r1-console-shell/tickets/story-open-console-through-bff-and-see-gateway-health.md), in a fresh chat with the build skill.
