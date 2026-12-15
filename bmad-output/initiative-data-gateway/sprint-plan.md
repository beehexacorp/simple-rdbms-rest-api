# Data gateway sprint plan — build waves, blockers and critical path

**Answer first.** Release 1 of the [data gateway initiative](initiative-data-gateway.md) is nine UI-visible epics, U1–U9 (Decision Z4, 2026-12-14), holding 50 entries. 49 of them fall into 16 build waves; wave 1 is the one story `tickets.py next` offers as ready to start now: 17.1 "Operators open the console through the BFF and see gateway health". Each later wave holds the entries that become ready once every earlier wave is done. No scheduled entry is `refined: false`. The critical path is 16 entries long, from 17.1 to 23.6. The Real-DB claims spike (25.6) is not scheduled: it waits on a DevOps-provided database. MCP agent access and the further dialect packs are on the product roadmap and are not on this board ([roadmap container](../initiative-data-gateway-roadmap/initiative-data-gateway-roadmap.md)). This plan holds no dates, effort estimates or capacity.

This sprint plan is a derived view, not a BMAD artifact: in BMAD v7 the build order is the `tickets.toml` order plus `after`, and the board is `tickets.py next` and `tickets.py status`; regenerate this file from `tickets.py status` after any ticket change.

## Source and method

Every row comes from the ticket script, `tickets.py`, on the repo store; nothing here is estimated by hand.

| Step | Command | What it gives |
| --- | --- | --- |
| Board state | `tickets.py status initiative-data-gateway` | Entries, titles, `after`, `refined`, the longest remaining chain; no `unpinned_after`, `undeclared_after`, `order_conflict`, drift or problems |
| Ready now | `tickets.py next initiative-data-gateway` | Wave 1: the `ready_to_start` row |
| Later waves | `/tmp/plan-tools/waves.py` | On a scratch copy of the tree, marks each wave done and asks `next` again; wave n is what `next` then offers |

`After` names prerequisites as `<epic id>.<entry id>`. PRD epic E0n is slice Un and initiative epic id 16+n: `19.4` is U3 (E03) story 4.

## Epics in build order

| Slice | PRD id | Epic id | Epic | Entries | What a person sees in the console |
| --- | --- | --- | --- | --- | --- |
| U1 | E01 | 17 | [epic-gw-u1-console-shell-and-health](tickets/epic-gw-u1-console-shell-and-health/epic-gw-u1-console-shell-and-health.md) | 2 | Console through the BFF; ✅ `Gateway reachable` or ❌ `Gateway unreachable` with Retry; every page in the navigation |
| U2 | E02 | 18 | [epic-gw-u2-system-store-and-settings](tickets/epic-gw-u2-system-store-and-settings/epic-gw-u2-system-store-and-settings.md) | 4 | Setup page with store status and key ring card; wizard switch to PostgreSQL or SQL Server (Firebird experimental); Settings page |
| U3 | E03 | 19 | [epic-gw-u3-connect-to-postgresql](tickets/epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md) | 9 | Connect sheet with PostgreSQL: Test, Save, list with search, filter and Load more; detail with read-only policy; Retest, Edit, Delete; Re-enter credentials |
| U4 | E04 | 20 | [epic-gw-u4-analyze-and-annotate-postgresql](tickets/epic-gw-u4-analyze-and-annotate-postgresql/epic-gw-u4-analyze-and-annotate-postgresql.md) | 4 | Stepper step 3 Analyze; Schema explorer with table tree, columns, notes, enums, hidden flags, history and Revert; Refresh with diff |
| U5 | E05 | 21 | [epic-gw-u5-preview-postgresql-sql](tickets/epic-gw-u5-preview-postgresql-sql/epic-gw-u5-preview-postgresql-sql.md) | 9 | SDL and CSDL tabs; Playground GraphQL and OData tabs; Dry run shows the PostgreSQL SQL and parameters or the error code |
| U6 | E06 | 22 | [epic-gw-u6-read-and-page-postgresql-rows](tickets/epic-gw-u6-read-and-page-postgresql-rows/epic-gw-u6-read-and-page-postgresql-rows.md) | 6 | Run fills the results table; Next page with no duplicate or skipped rows; page size and X-Cursor-Columns |
| U7 | E07 | 23 | [epic-gw-u7-write-postgresql-rows](tickets/epic-gw-u7-write-postgresql-rows/epic-gw-u7-write-postgresql-rows.md) | 6 | Create, update, delete, upsert and OData writes from the playground; dry-run write SQL; write-limit-exceeded details |
| U8 | E08 | 24 | [epic-gw-u8-monitor-connections-and-jobs](tickets/epic-gw-u8-monitor-connections-and-jobs/epic-gw-u8-monitor-connections-and-jobs.md) | 4 | Background jobs page; Checks tab; Connections monitor badges and actions; Schema changed with Refresh schema |
| U9 | E09 | 25 | [epic-gw-u9-firebird-end-to-end](tickets/epic-gw-u9-firebird-end-to-end/epic-gw-u9-firebird-end-to-end.md) | 6 | Firebird in the Connect sheet: test, save, analyze, preview, read, page and write; Firebird store card experimental until verified |

```mermaid
flowchart LR
  U1[U1 Console shell] --> U2[U2 Store and settings] --> U3[U3 Connect to PostgreSQL] --> U4[U4 Analyze and annotate] --> U5[U5 Preview SQL] --> U6[U6 Read and page] --> U7[U7 Write rows] --> U9[U9 Firebird end to end]
  U4 --> U8[U8 Monitor] --> U9
```

## Waves at a glance

| Wave | Entries | `refined: false` | Entries in the wave |
| --- | --- | --- | --- |
| 1 | 1 | — | 17.1 |
| 2 | 2 | — | 17.2, 19.1 |
| 3 | 4 | — | 18.1, 19.2, 21.1, 21.2 |
| 4 | 5 | — | 18.2, 18.4, 19.3, 21.3, 21.4 |
| 5 | 5 | — | 18.3, 19.4, 21.5, 22.1, 23.1 |
| 6 | 4 | — | 19.5, 21.7, 23.2, 25.1 |
| 7 | 4 | — | 19.6, 19.8, 20.1, 22.2 |
| 8 | 5 | — | 19.7, 19.9, 20.2, 23.3, 24.1 |
| 9 | 3 | — | 20.3, 24.2, 25.5 |
| 10 | 1 | — | 20.4 |
| 11 | 2 | — | 21.6, 24.3 |
| 12 | 4 | — | 21.8, 22.3, 24.4, 25.2 |
| 13 | 3 | — | 21.9, 22.4, 23.4 |
| 14 | 2 | — | 22.5, 25.3 |
| 15 | 3 | — | 22.6, 23.5, 25.4 |
| 16 | 1 | — | 23.6 |
| **Total** | **49** | **0** | |

## Waves in build order

### Wave 1 — ready to start now

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U1 Console shell and health | 17.1 | [Operators open the console through the BFF and see gateway health](tickets/epic-gw-u1-console-shell-and-health/tickets/story-open-console-through-bff-and-see-gateway-health.md) | — | true | on the critical path |

### Wave 2 — ready once wave 1 is done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U1 Console shell and health | 17.2 | [Operators navigate every planned page of the console](tickets/epic-gw-u1-console-shell-and-health/tickets/story-navigate-every-planned-page-of-the-console.md) | 17.1 | true |  |
| U3 Connect to PostgreSQL | 19.1 | [Define the neutral pipeline contracts, QueryIR and the dialect registry](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md) | 17.1 | true | on the critical path |

### Wave 3 — ready once waves 1–2 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U2 System store and settings | 18.1 | [Start with zero config on a SQLite system store](tickets/epic-gw-u2-system-store-and-settings/tickets/story-start-with-zero-config.md) | 17.1, 17.2 | true |  |
| U3 Connect to PostgreSQL | 19.2 | [Open target connections and classify open failures](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md) | 19.1 | true | on the critical path |
| U5 Preview SQL | 21.1 | [Validate QueryIR against the snapshot, policy and capabilities](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-validate-queryir.md) | 19.1 | true |  |
| U5 Preview SQL | 21.2 | [Translate GraphQL requests into QueryIR](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-translate-graphql-to-queryir.md) | 19.1 | true |  |

### Wave 4 — ready once waves 1–3 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U2 System store and settings | 18.2 | [Protect secrets with a machine-bound key ring](tickets/epic-gw-u2-system-store-and-settings/tickets/story-protect-secrets-with-key-ring.md) | 18.1 | true |  |
| U2 System store and settings | 18.4 | [Operators read and change runtime settings](tickets/epic-gw-u2-system-store-and-settings/tickets/story-read-and-change-runtime-settings.md) | 18.1, 17.2 | true |  |
| U3 Connect to PostgreSQL | 19.3 | [Developers test a connection string from the Connect sheet](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md) | 17.2, 19.1, 19.2 | true | on the critical path |
| U5 Preview SQL | 21.3 | [Translate OData requests into QueryIR](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-translate-odata-to-queryir.md) | 19.1, 21.2 | true |  |
| U5 Preview SQL | 21.4 | [Generate read SQL in the base SqlGenerator](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md) | 19.1, 21.1 | true |  |

### Wave 5 — ready once waves 1–4 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U2 System store and settings | 18.3 | [Configure the system store from the setup wizard](tickets/epic-gw-u2-system-store-and-settings/tickets/story-switch-system-store.md) | 18.1, 18.2 | true |  |
| U3 Connect to PostgreSQL | 19.4 | [Developers test a PostgreSQL connection string from the Connect sheet](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-postgresql-connection-string-from-the-connect-sheet.md) | 19.1, 19.2, 19.3 | true | on the critical path |
| U5 Preview SQL | 21.5 | [Compile GraphQL and OData requests through the golden harness and the dry-run pipeline](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md) | 21.1, 21.2, 21.3, 21.4 | true |  |
| U6 Read and page rows | 22.1 | [Execute reads in the CommandExecutor](tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-execute-reads-in-the-commandexecutor.md) | 19.2, 21.4 | true |  |
| U7 Write rows | 23.1 | [Generate write and upsert SQL in the base SqlGenerator](tickets/epic-gw-u7-write-postgresql-rows/tickets/story-generate-write-sql.md) | 21.2, 21.4 | true |  |

### Wave 6 — ready once waves 1–5 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U3 Connect to PostgreSQL | 19.5 | [Developers save a tested connection from the stepper and see it listed](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-save-a-tested-connection-from-the-stepper-and-see-it-listed.md) | 19.4, 18.2, 18.4 | true | on the critical path |
| U5 Preview SQL | 21.7 | [Read SQL for PostgreSQL](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-read-sql-postgresql.md) | 19.4, 21.4, 21.5 | true |  |
| U7 Write rows | 23.2 | [Execute writes in the CommandExecutor](tickets/epic-gw-u7-write-postgresql-rows/tickets/story-execute-writes-in-the-commandexecutor.md) | 23.1, 22.1 | true |  |
| U9 Firebird | 25.1 | [Connect to Firebird](tickets/epic-gw-u9-firebird-end-to-end/tickets/story-connect-firebird.md) | 19.1, 19.2, 19.3, 19.4 | true |  |

### Wave 7 — ready once waves 1–6 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U3 Connect to PostgreSQL | 19.6 | [Developers view, edit, retest and delete a connection](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-view-edit-retest-and-delete-a-connection.md) | 19.5 | true |  |
| U3 Connect to PostgreSQL | 19.8 | [Developers find connections by search, filter and cursor pages](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-find-connections-by-search-filter-and-cursor-pages.md) | 19.5 | true |  |
| U4 Analyze and annotate | 20.1 | [Developers analyze a connection from the Connect stepper](tickets/epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md) | 19.1, 19.5, 18.4 | true | on the critical path |
| U6 Read and page rows | 22.2 | [Execute PostgreSQL reads with the mocked driver](tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-execute-postgresql-reads-with-the-mocked-driver.md) | 22.1, 21.7 | true |  |

### Wave 8 — ready once waves 1–7 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U3 Connect to PostgreSQL | 19.7 | [Developers see a connection's policy and change it through the API](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-see-a-connections-policy-and-change-it-through-the-api.md) | 19.6 | true |  |
| U3 Connect to PostgreSQL | 19.9 | [Developers recover connections after a key mismatch](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-recover-connections-after-a-key-mismatch.md) | 19.6 | true |  |
| U4 Analyze and annotate | 20.2 | [Developers analyze a PostgreSQL database and see its schema](tickets/epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-postgresql-database-and-see-its-schema.md) | 19.4, 20.1 | true | on the critical path |
| U7 Write rows | 23.3 | [Write SQL and errors for PostgreSQL](tickets/epic-gw-u7-write-postgresql-rows/tickets/story-write-sql-postgresql.md) | 23.1, 23.2, 21.7, 22.2 | true |  |
| U8 Monitor | 24.1 | [Operators see the background jobs run on schedule](tickets/epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-see-the-background-jobs-run-on-schedule.md) | 18.1, 18.4, 20.1 | true |  |

### Wave 9 — ready once waves 1–8 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U4 Analyze and annotate | 20.3 | [Developers browse the analyzed schema in the Schema explorer](tickets/epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-browse-the-analyzed-schema-in-the-schema-explorer.md) | 20.2 | true | on the critical path |
| U8 Monitor | 24.2 | [Operators edit, enable, disable and run background jobs now](tickets/epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-edit-enable-disable-and-run-background-jobs-now.md) | 24.1 | true |  |
| U9 Firebird | 25.5 | [Operators see the Firebird store provider verified before its experimental flag is removed](tickets/epic-gw-u9-firebird-end-to-end/tickets/story-operators-see-the-firebird-store-provider-verified.md) | 18.1, 18.3, 19.5, 20.1, 24.1 | true |  |

### Wave 10 — ready once waves 1–9 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U4 Analyze and annotate | 20.4 | [Developers annotate tables and columns in the Schema explorer](tickets/epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-annotate-tables-and-columns-in-the-schema-explorer.md) | 20.3 | true | on the critical path |

### Wave 11 — ready once waves 1–10 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U5 Preview SQL | 21.6 | [Developers read the generated GraphQL SDL and OData $metadata](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) | 20.2, 20.4, 21.1, 21.2, 21.3, 21.4, 21.5 | true | on the critical path |
| U8 Monitor | 24.3 | [Operators watch connection health on the Connections monitor](tickets/epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-watch-connection-health-on-the-connections-monitor.md) | 24.2, 19.1, 19.6, 19.8, 19.9, 20.4 | true |  |

### Wave 12 — ready once waves 1–11 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U5 Preview SQL | 21.8 | [Developers preview a GraphQL read's PostgreSQL SQL in the playground](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-preview-a-graphql-reads-postgresql-sql-in-the-playground.md) | 17.2, 21.6, 21.7 | true |  |
| U6 Read and page rows | 22.3 | [Read a table page through /graphql](tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-read-through-graphql.md) | 22.1, 22.2, 21.2, 21.5, 21.6 | true | on the critical path |
| U8 Monitor | 24.4 | [Operators see schema drift and stalled analyze runs](tickets/epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-see-schema-drift-and-stalled-analyze-runs.md) | 24.2, 24.3, 20.1 | true |  |
| U9 Firebird | 25.2 | [Analyze Firebird](tickets/epic-gw-u9-firebird-end-to-end/tickets/story-analyze-firebird.md) | 25.1, 20.1, 20.2, 21.6 | true |  |

### Wave 13 — ready once waves 1–12 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U5 Preview SQL | 21.9 | [Developers preview an OData read's PostgreSQL SQL in the playground](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-preview-an-odata-reads-postgresql-sql-in-the-playground.md) | 21.3, 21.8 | true |  |
| U6 Read and page rows | 22.4 | [Page with signed keyset cursors](tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-page-with-keyset-cursors.md) | 22.3 | true | on the critical path |
| U7 Write rows | 23.4 | [Create, update, delete and upsert rows through /graphql](tickets/epic-gw-u7-write-postgresql-rows/tickets/story-graphql-create-update-delete.md) | 23.1, 23.2, 23.3, 21.1, 21.2, 21.5, 22.3 | true |  |

### Wave 14 — ready once waves 1–13 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U6 Read and page rows | 22.5 | [Read and page through OData](tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-read-through-odata.md) | 22.4, 21.3, 21.6 | true | on the critical path |
| U9 Firebird | 25.3 | [Read SQL for Firebird](tickets/epic-gw-u9-firebird-end-to-end/tickets/story-read-sql-firebird.md) | 25.2, 21.4, 21.5, 21.7, 22.2, 22.4 | true |  |

### Wave 15 — ready once waves 1–14 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U6 Read and page rows | 22.6 | [Developers run reads and page rows in the playground](tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-developers-run-reads-and-page-rows-in-the-playground.md) | 22.3, 22.4, 22.5, 21.8, 21.9 | true |  |
| U7 Write rows | 23.5 | [Write rows by key through /odata (POST, PATCH, PUT, DELETE)](tickets/epic-gw-u7-write-postgresql-rows/tickets/story-odata-key-writes.md) | 23.1, 23.2, 23.3, 21.3, 21.5, 22.5 | true | on the critical path |
| U9 Firebird | 25.4 | [Write SQL and errors for Firebird](tickets/epic-gw-u9-firebird-end-to-end/tickets/story-write-sql-firebird.md) | 25.3, 23.1, 23.2, 23.3 | true |  |

### Wave 16 — ready once waves 1–15 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| U7 Write rows | 23.6 | [Run mutations and OData writes from the playground](tickets/epic-gw-u7-write-postgresql-rows/tickets/story-run-mutations-and-odata-writes-from-the-playground.md) | 23.4, 23.5, 22.6 | true | on the critical path |

## Critical path

The longest remaining chain from `tickets.py status` has 16 entries; it sets the minimum number of waves.

| Step | Entry | Epic | Title | Refined |
| --- | --- | --- | --- | --- |
| 1 | 17.1 | U1 Console shell and health | Operators open the console through the BFF and see gateway health | true |
| 2 | 19.1 | U3 Connect to PostgreSQL | Define the neutral pipeline contracts, QueryIR and the dialect registry | true |
| 3 | 19.2 | U3 Connect to PostgreSQL | Open target connections and classify open failures | true |
| 4 | 19.3 | U3 Connect to PostgreSQL | Developers test a connection string from the Connect sheet | true |
| 5 | 19.4 | U3 Connect to PostgreSQL | Developers test a PostgreSQL connection string from the Connect sheet | true |
| 6 | 19.5 | U3 Connect to PostgreSQL | Developers save a tested connection from the stepper and see it listed | true |
| 7 | 20.1 | U4 Analyze and annotate | Developers analyze a connection from the Connect stepper | true |
| 8 | 20.2 | U4 Analyze and annotate | Developers analyze a PostgreSQL database and see its schema | true |
| 9 | 20.3 | U4 Analyze and annotate | Developers browse the analyzed schema in the Schema explorer | true |
| 10 | 20.4 | U4 Analyze and annotate | Developers annotate tables and columns in the Schema explorer | true |
| 11 | 21.6 | U5 Preview SQL | Developers read the generated GraphQL SDL and OData $metadata | true |
| 12 | 22.3 | U6 Read and page rows | Read a table page through /graphql | true |
| 13 | 22.4 | U6 Read and page rows | Page with signed keyset cursors | true |
| 14 | 22.5 | U6 Read and page rows | Read and page through OData | true |
| 15 | 23.5 | U7 Write rows | Write rows by key through /odata (POST, PATCH, PUT, DELETE) | true |
| 16 | 23.6 | U7 Write rows | Run mutations and OData writes from the playground | true |

```mermaid
flowchart LR
  n17_1["17.1 U1 Console shell and health"]
  n19_1["19.1 U3 Connect to PostgreSQL"]
  n19_2["19.2 U3 Connect to PostgreSQL"]
  n19_3["19.3 U3 Connect to PostgreSQL"]
  n19_4["19.4 U3 Connect to PostgreSQL"]
  n19_5["19.5 U3 Connect to PostgreSQL"]
  n20_1["20.1 U4 Analyze and annotate"]
  n20_2["20.2 U4 Analyze and annotate"]
  n20_3["20.3 U4 Analyze and annotate"]
  n20_4["20.4 U4 Analyze and annotate"]
  n21_6["21.6 U5 Preview SQL"]
  n22_3["22.3 U6 Read and page rows"]
  n22_4["22.4 U6 Read and page rows"]
  n22_5["22.5 U6 Read and page rows"]
  n23_5["23.5 U7 Write rows"]
  n23_6["23.6 U7 Write rows"]
  n17_1 --> n19_1 --> n19_2 --> n19_3 --> n19_4 --> n19_5 --> n20_1 --> n20_2 --> n20_3 --> n20_4 --> n21_6 --> n22_3 --> n22_4 --> n22_5 --> n23_5 --> n23_6
```

## Not scheduled

| Entry | Epic | Title | Why `next` never offers it |
| --- | --- | --- | --- |
| 25.6 | U9 Firebird | [Real-DB claims list: which claims hold on DevOps-provided databases?](tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) | It carries an `Unknown:` line: it runs only when the user provides a DevOps-prepared database and designates the claims (Decisions O2 and N5). |

On the product roadmap, not on this board: MCP agent access (old 8.1–8.4) and the dialect packs SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+, SQL Server 2008 / 2008 R2 and the Oracle placeholder, in the [roadmap container](../initiative-data-gateway-roadmap/initiative-data-gateway-roadmap.md) (Decisions Z2 and Z3).

## Old → new refs (Decision Z4 re-cut, 2026-12-14)

| Old ref | New ref | Old ref | New ref | Old ref | New ref |
| --- | --- | --- | --- | --- | --- |
| 1.1 | 17.1 | 1.2 | 17.2 | 2.1 | 18.1 |
| 2.2 | 18.2 | 2.3 | 18.3 | 2.4 | 18.4 |
| 3.1 | 19.1 | 3.7 | 19.2 | 4.1 | 19.3 |
| 11.6 | 19.4 | 4.2 | 19.5 | 4.5 | 19.6 |
| 4.3 | 19.7 | 4.4 | 19.8 | 4.6 | 19.9 |
| 5.3 | 20.1 | 11.1 | 20.2 | 5.5 | 20.3 |
| 5.4 | 20.4 | 3.2 | 21.1 | 3.3 | 21.2 |
| 3.4 | 21.3 | 3.5 | 21.4 | 3.8 | 21.5 |
| 5.2 | 21.6 | 11.7 | 21.7 | 6.4 | 21.8 |
| 6.6 | 21.9 | 3.7b | 22.1 | 11.7b | 22.2 |
| 6.2 | 22.3 | 6.3 | 22.4 | 6.5 | 22.5 |
| 6.4b+6.6b | 22.6 | 3.6 | 23.1 | 3.7c | 23.2 |
| 11.8 | 23.3 | 7.1 | 23.4 | 7.2 | 23.5 |
| 7.4 | 23.6 | 5.6 | 24.1 | 5.7 | 24.2 |
| 5.8 | 24.3 | 5.9 | 24.4 | 9.6 | 25.1 |
| 9.1 | 25.2 | 9.7 | 25.3 | 9.8 | 25.4 |
| 8.5 | 25.5 | 8.6 | 25.6 |  |  |

Split parts: `3.7b` read execution, `3.7c` write execution, `11.7b` PostgreSQL mocked-driver execution, `6.4b+6.6b` playground real runs. Old 8.1–8.4, 10.x and 12.x–16.x keep their refs in the roadmap container.

## Status board

Generated from `tickets.py status initiative-data-gateway` on 2026-12-15; regenerate it after any ticket change and never edit a status by hand. Refinement comes from each leaf file's `refined`, the BMAD status from its `status` (set by `tickets.py mark`), and the board state from that status (`tickets.py` maps it).

| Your word | BMAD field and value | Board state |
| --- | --- | --- |
| Draft | `refined: false` (status `draft` or not set) | 📋 backlog |
| Approved | `refined: true`, status `ready-for-dev` (or not set) | 📋 backlog |
| Doing | status `in-progress` (or `blocked`, which also shows as in-progress) | 🔨 in-progress |
| Review | status `in-review` or `built` | 🔍 review |
| Done | status `done` | 🏁 done |
| Dropped | status `dropped`; kept for history and its id is never reused | 🗑️ dropped |

⚪ not set means the leaf file has no `status` yet, which `tickets.py` reads as backlog. 🗂️ planned means the entry has no leaf file yet (`tickets.py pull` writes one). Dropped tickets keep their last `refined` value.

### Status counts per epic

| Epic | Tickets | Refinement | BMAD status | Board state |
| --- | --- | --- | --- | --- |
| 17 Console shell and gateway health (U1) | 2 | 📝 Draft 0 · ✅ Approved 2 | ⚪ not set 2 | 📋 backlog 2 |
| 18 System store, key ring and settings (U2) | 4 | 📝 Draft 0 · ✅ Approved 4 | ⚪ not set 4 | 📋 backlog 4 |
| 19 Connect to PostgreSQL (U3) | 9 | 📝 Draft 0 · ✅ Approved 9 | ⚪ not set 9 | 📋 backlog 9 |
| 20 Analyze and annotate a PostgreSQL schema (U4) | 4 | 📝 Draft 0 · ✅ Approved 4 | ⚪ not set 4 | 📋 backlog 4 |
| 21 Preview PostgreSQL SQL in the playground (U5) | 9 | 📝 Draft 0 · ✅ Approved 9 | ⚪ not set 9 | 📋 backlog 9 |
| 22 Read and page PostgreSQL rows (U6) | 6 | 📝 Draft 0 · ✅ Approved 6 | ⚪ not set 6 | 📋 backlog 6 |
| 23 Write PostgreSQL rows from the playground (U7) | 6 | 📝 Draft 0 · ✅ Approved 6 | ⚪ not set 6 | 📋 backlog 6 |
| 24 Monitor connections and background jobs (U8) | 4 | 📝 Draft 0 · ✅ Approved 4 | ⚪ not set 4 | 📋 backlog 4 |
| 25 Firebird end to end (U9) | 6 | 📝 Draft 0 · ✅ Approved 6 | ⚪ not set 6 | 📋 backlog 6 |
| **Total** | **50** | 📝 Draft 0 · ✅ Approved 50 | ⚪ not set 50 | 📋 backlog 50 |

### Every ticket

Rows are in build order. Prerequisites are the ticket's declared `after` as `<epic id>.<entry id>`; an epic gate waits for that ticket or epic to be done.

| Epic | Ref | Title | Type | Refinement | BMAD status | Board state | Prerequisites |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 17 Console shell and gateway health (U1) | 17.1 | [Operators open the console through the BFF and see gateway health](tickets/epic-gw-u1-console-shell-and-health/tickets/story-open-console-through-bff-and-see-gateway-health.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | — |
| 17 Console shell and gateway health (U1) | 17.2 | [Operators navigate every planned page of the console](tickets/epic-gw-u1-console-shell-and-health/tickets/story-navigate-every-planned-page-of-the-console.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 17.1 |
| 18 System store, key ring and settings (U2) | 18.1 | [Start with zero config on a SQLite system store](tickets/epic-gw-u2-system-store-and-settings/tickets/story-start-with-zero-config.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 17.1, 17.2 |
| 18 System store, key ring and settings (U2) | 18.2 | [Protect secrets with a machine-bound key ring](tickets/epic-gw-u2-system-store-and-settings/tickets/story-protect-secrets-with-key-ring.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 18.1 |
| 18 System store, key ring and settings (U2) | 18.3 | [Configure the system store from the setup wizard](tickets/epic-gw-u2-system-store-and-settings/tickets/story-switch-system-store.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 18.1, 18.2 |
| 18 System store, key ring and settings (U2) | 18.4 | [Operators read and change runtime settings](tickets/epic-gw-u2-system-store-and-settings/tickets/story-read-and-change-runtime-settings.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 18.1, 17.2 |
| 19 Connect to PostgreSQL (U3) | 19.1 | [Define the neutral pipeline contracts, QueryIR and the dialect registry](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 17.1 |
| 19 Connect to PostgreSQL (U3) | 19.2 | [Open target connections and classify open failures](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.1 |
| 19 Connect to PostgreSQL (U3) | 19.3 | [Developers test a connection string from the Connect sheet](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-connection-string-from-the-connect-sheet.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 17.2, 19.1, 19.2 |
| 19 Connect to PostgreSQL (U3) | 19.4 | [Developers test a PostgreSQL connection string from the Connect sheet](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-postgresql-connection-string-from-the-connect-sheet.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.1, 19.2, 19.3 |
| 19 Connect to PostgreSQL (U3) | 19.5 | [Developers save a tested connection from the stepper and see it listed](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-save-a-tested-connection-from-the-stepper-and-see-it-listed.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.4, 18.2, 18.4 |
| 19 Connect to PostgreSQL (U3) | 19.6 | [Developers view, edit, retest and delete a connection](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-view-edit-retest-and-delete-a-connection.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.5 |
| 19 Connect to PostgreSQL (U3) | 19.7 | [Developers see a connection's policy and change it through the API](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-see-a-connections-policy-and-change-it-through-the-api.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.6 |
| 19 Connect to PostgreSQL (U3) | 19.8 | [Developers find connections by search, filter and cursor pages](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-find-connections-by-search-filter-and-cursor-pages.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.5 |
| 19 Connect to PostgreSQL (U3) | 19.9 | [Developers recover connections after a key mismatch](tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-recover-connections-after-a-key-mismatch.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.6 |
| 20 Analyze and annotate a PostgreSQL schema (U4) | 20.1 | [Developers analyze a connection from the Connect stepper](tickets/epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.1, 19.5, 18.4 |
| 20 Analyze and annotate a PostgreSQL schema (U4) | 20.2 | [Developers analyze a PostgreSQL database and see its schema](tickets/epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-postgresql-database-and-see-its-schema.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.4, 20.1 |
| 20 Analyze and annotate a PostgreSQL schema (U4) | 20.3 | [Developers browse the analyzed schema in the Schema explorer](tickets/epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-browse-the-analyzed-schema-in-the-schema-explorer.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 20.2 |
| 20 Analyze and annotate a PostgreSQL schema (U4) | 20.4 | [Developers annotate tables and columns in the Schema explorer](tickets/epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-annotate-tables-and-columns-in-the-schema-explorer.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 20.3 |
| 21 Preview PostgreSQL SQL in the playground (U5) | 21.1 | [Validate QueryIR against the snapshot, policy and capabilities](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-validate-queryir.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.1 |
| 21 Preview PostgreSQL SQL in the playground (U5) | 21.2 | [Translate GraphQL requests into QueryIR](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-translate-graphql-to-queryir.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.1 |
| 21 Preview PostgreSQL SQL in the playground (U5) | 21.3 | [Translate OData requests into QueryIR](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-translate-odata-to-queryir.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.1, 21.2 |
| 21 Preview PostgreSQL SQL in the playground (U5) | 21.4 | [Generate read SQL in the base SqlGenerator](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.1, 21.1 |
| 21 Preview PostgreSQL SQL in the playground (U5) | 21.5 | [Compile GraphQL and OData requests through the golden harness and the dry-run pipeline](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 21.1, 21.2, 21.3, 21.4 |
| 21 Preview PostgreSQL SQL in the playground (U5) | 21.6 | [Developers read the generated GraphQL SDL and OData $metadata](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 20.2, 20.4, 21.1, 21.2, 21.3, 21.4, 21.5 |
| 21 Preview PostgreSQL SQL in the playground (U5) | 21.7 | [Read SQL for PostgreSQL](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-read-sql-postgresql.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.4, 21.4, 21.5 |
| 21 Preview PostgreSQL SQL in the playground (U5) | 21.8 | [Developers preview a GraphQL read's PostgreSQL SQL in the playground](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-preview-a-graphql-reads-postgresql-sql-in-the-playground.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 17.2, 21.6, 21.7 |
| 21 Preview PostgreSQL SQL in the playground (U5) | 21.9 | [Developers preview an OData read's PostgreSQL SQL in the playground](tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-preview-an-odata-reads-postgresql-sql-in-the-playground.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 21.3, 21.8 |
| 22 Read and page PostgreSQL rows (U6) | 22.1 | [Execute reads in the CommandExecutor](tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-execute-reads-in-the-commandexecutor.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.2, 21.4 |
| 22 Read and page PostgreSQL rows (U6) | 22.2 | [Execute PostgreSQL reads with the mocked driver](tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-execute-postgresql-reads-with-the-mocked-driver.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 22.1, 21.7 |
| 22 Read and page PostgreSQL rows (U6) | 22.3 | [Read a table page through /graphql](tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-read-through-graphql.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 22.1, 22.2, 21.2, 21.5, 21.6 |
| 22 Read and page PostgreSQL rows (U6) | 22.4 | [Page with signed keyset cursors](tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-page-with-keyset-cursors.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 22.3 |
| 22 Read and page PostgreSQL rows (U6) | 22.5 | [Read and page through OData](tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-read-through-odata.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 22.4, 21.3, 21.6 |
| 22 Read and page PostgreSQL rows (U6) | 22.6 | [Developers run reads and page rows in the playground](tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-developers-run-reads-and-page-rows-in-the-playground.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 22.3, 22.4, 22.5, 21.8, 21.9 |
| 23 Write PostgreSQL rows from the playground (U7) | 23.1 | [Generate write and upsert SQL in the base SqlGenerator](tickets/epic-gw-u7-write-postgresql-rows/tickets/story-generate-write-sql.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 21.2, 21.4 |
| 23 Write PostgreSQL rows from the playground (U7) | 23.2 | [Execute writes in the CommandExecutor](tickets/epic-gw-u7-write-postgresql-rows/tickets/story-execute-writes-in-the-commandexecutor.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 23.1, 22.1 |
| 23 Write PostgreSQL rows from the playground (U7) | 23.3 | [Write SQL and errors for PostgreSQL](tickets/epic-gw-u7-write-postgresql-rows/tickets/story-write-sql-postgresql.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 23.1, 23.2, 21.7, 22.2 |
| 23 Write PostgreSQL rows from the playground (U7) | 23.4 | [Create, update, delete and upsert rows through /graphql](tickets/epic-gw-u7-write-postgresql-rows/tickets/story-graphql-create-update-delete.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 23.1, 23.2, 23.3, 21.1, 21.2, 21.5, 22.3 |
| 23 Write PostgreSQL rows from the playground (U7) | 23.5 | [Write rows by key through /odata (POST, PATCH, PUT, DELETE)](tickets/epic-gw-u7-write-postgresql-rows/tickets/story-odata-key-writes.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 23.1, 23.2, 23.3, 21.3, 21.5, 22.5 |
| 23 Write PostgreSQL rows from the playground (U7) | 23.6 | [Run mutations and OData writes from the playground](tickets/epic-gw-u7-write-postgresql-rows/tickets/story-run-mutations-and-odata-writes-from-the-playground.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 23.4, 23.5, 22.6 |
| 24 Monitor connections and background jobs (U8) | 24.1 | [Operators see the background jobs run on schedule](tickets/epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-see-the-background-jobs-run-on-schedule.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 18.1, 18.4, 20.1 |
| 24 Monitor connections and background jobs (U8) | 24.2 | [Operators edit, enable, disable and run background jobs now](tickets/epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-edit-enable-disable-and-run-background-jobs-now.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 24.1 |
| 24 Monitor connections and background jobs (U8) | 24.3 | [Operators watch connection health on the Connections monitor](tickets/epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-watch-connection-health-on-the-connections-monitor.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 24.2, 19.1, 19.6, 19.8, 19.9, 20.4 |
| 24 Monitor connections and background jobs (U8) | 24.4 | [Operators see schema drift and stalled analyze runs](tickets/epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-see-schema-drift-and-stalled-analyze-runs.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 24.2, 24.3, 20.1 |
| 25 Firebird end to end (U9) | 25.1 | [Connect to Firebird](tickets/epic-gw-u9-firebird-end-to-end/tickets/story-connect-firebird.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 19.1, 19.2, 19.3, 19.4 |
| 25 Firebird end to end (U9) | 25.2 | [Analyze Firebird](tickets/epic-gw-u9-firebird-end-to-end/tickets/story-analyze-firebird.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 25.1, 20.1, 20.2, 21.6 |
| 25 Firebird end to end (U9) | 25.3 | [Read SQL for Firebird](tickets/epic-gw-u9-firebird-end-to-end/tickets/story-read-sql-firebird.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 25.2, 21.4, 21.5, 21.7, 22.2, 22.4 |
| 25 Firebird end to end (U9) | 25.4 | [Write SQL and errors for Firebird](tickets/epic-gw-u9-firebird-end-to-end/tickets/story-write-sql-firebird.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 25.3, 23.1, 23.2, 23.3 |
| 25 Firebird end to end (U9) | 25.5 | [Operators see the Firebird store provider verified before its experimental flag is removed](tickets/epic-gw-u9-firebird-end-to-end/tickets/story-operators-see-the-firebird-store-provider-verified.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 18.1, 18.3, 19.5, 20.1, 24.1 |
| 25 Firebird end to end (U9) | 25.6 | [Real-DB claims list: which claims hold on DevOps-provided databases?](tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) | spike | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | — |

## Next step

Start wave 1: 17.1, [Operators open the console through the BFF and see gateway health](tickets/epic-gw-u1-console-shell-and-health/tickets/story-open-console-through-bff-and-see-gateway-health.md), in a fresh chat with the build skill.
