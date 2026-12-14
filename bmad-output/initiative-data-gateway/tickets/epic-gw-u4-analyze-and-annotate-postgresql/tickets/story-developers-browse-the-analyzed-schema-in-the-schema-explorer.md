---
id: 3
type: story
title: "Developers browse the analyzed schema in the Schema explorer"
parent: epic-gw-u4-analyze-and-annotate-postgresql
covers: ["E04-REQ-02", "E04-REQ-03"]
okrs: []
invariants: ["INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md"]
after: [2]
refined: true
hitl: false
risk: low
---

# Developers browse the analyzed schema in the Schema explorer

## Description

A developer opens the Schema explorer of an analyzed connection, finds tables in a searchable tree, reads their columns and sees what changed after a refresh. A connection that was never analyzed shows how to analyze it.

## Requirements

- **E04-REQ-03 — Schema read:** WHEN the console requests `GET /api/v1/connections/{id}/schema`, the gateway shall return the current snapshot's tables and columns.
- **E04-REQ-03 — Not analyzed (gateway):** IF the connection has no current snapshot, THEN the gateway shall answer 409 `not-analyzed`.
- **E04-REQ-02 — List snapshots:** WHEN `GET /api/v1/connections/{id}/snapshots` is called, the gateway shall list the connection's snapshots by `version:desc` in cursor pages.
- **E04-REQ-03 — Connection chooser:** WHEN a developer opens the Schema navigation entry (`/schema`), the console shall list the saved connections by name and dialect and open `/connections/:id/schema` for the one picked.
- **E04-REQ-03 — No connection:** IF no connection is saved, THEN the `/schema` page shall show the empty state "No connection yet" with a link to Connections.
- **E04-REQ-03 — Tree:** WHEN a developer opens the Schema explorer of an analyzed connection, the console shall list its tables and views with a search box.
- **E04-REQ-03 — Tree markers:** The console shall mark read-only tables and tables without a primary key in the tree.
- **E04-REQ-03 — Columns:** WHEN the developer selects a table, the console shall show each column's name, type, nullability and key.
- **E04-REQ-03 — Not analyzed (console):** IF the gateway answers `not-analyzed`, THEN the console shall show the not-analyzed message with a **Run analyze** action.
- **E04-REQ-03 — Refresh:** WHEN the developer clicks **Refresh (analyze)**, the console shall start an analyze run and show its status.
- **E04-REQ-03 — Diff summary:** WHEN the refresh run succeeds, the console shall show the added, removed and changed tables in a dialog.

## Invariants & Boundaries

- Binding invariants: INV-24 (console design)
- Must not change: the analyze run and snapshot rules of story 20.1; the explorer is read-only until story 20.4 adds annotation editing.
- Handoff: story 20.4 merges annotations into the schema read and adds the note, enum and hidden columns, the history popover and the orphan marker; story 21.6 (U5) adds the SDL and `$metadata` tabs.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E04-REQ-03 Schema read | Connection analyzed from the normalized fixture | 200 with every table, view and column of the current snapshot | API test |
| E04-REQ-03 Not analyzed (gateway) | Saved connection, never analyzed | 409 `not-analyzed` ProblemDetails | API test |
| E04-REQ-02 List snapshots | List snapshots after 3 schema changes | Versions 3, 2, 1; `first=2` returns 2 items and an `endCursor` | API test |
| E04-REQ-03 Tree, Tree markers | PostgreSQL connection analyzed with the mocked Npgsql driver serving the story 20.2 fixture catalog; open the explorer; type `ord` in the search box | Only `orders`, `order_lines` and `open_orders` listed; the view `open_orders` and the no-PK table `archive.audit_log` carry the read-only and no-PK markers | Playwright |
| E04-REQ-03 Connection chooser, No connection | Click the Schema navigation entry with no saved connection; then save the PostgreSQL connection `sales-pg` (mocked Npgsql driver) and click it again | "No connection yet" with a link to Connections; then a list showing `sales-pg` and `PostgreSQL`; picking it opens `/connections/<id>/schema` | Playwright |
| E04-REQ-03 Columns | Same connection; select `public.orders` | Columns with name, type, nullable and key | Playwright |
| E04-REQ-03 Not analyzed (console) | Open the explorer of a never-analyzed PostgreSQL connection (mocked Npgsql driver) | Not-analyzed message with **Run analyze**; clicking it starts a run | Playwright |
| E04-REQ-03 Refresh, Diff summary | The mocked Npgsql driver's catalog script gains `public.returns`, then **Refresh (analyze)** | Run status shown; dialog lists `public.returns` as added | Playwright |
| INV-24 | Schema explorer page | Built from `@beehexa/shadcn-vue` and tokens; steiger and the design-system check pass | CI lint |

Verify: In the console, open the Schema explorer of a PostgreSQL connection analyzed through the mocked Npgsql driver, search the tree, select a table and read its columns, then click **Refresh (analyze)** after the mocked catalog gains a table and see it listed as added in the diff dialog; a never-analyzed connection shows **Run analyze**.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u4-analyze-and-annotate-postgresql/epic-gw-u4-analyze-and-annotate-postgresql.md
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#schema-explorer), section Schema explorer
- design — [06-analyze-and-annotations.md](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md#analyze-api-data-plane), sections Analyze API (diff), Annotations API (`GET …/schema`)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md), Schema Catalog rows GetSchema and ListSnapshots
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity), Snapshot row

## Notes

- Decision: 2026-12-14 (Decision N3 re-slice). Former story 5 "Schema explorer page" now holds only the browse journey; its stepper part moved to story 20.1, inline annotation to story 20.4 and the SDL and `$metadata` tabs to [story 21.6](../../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md). The snapshot list (E04-REQ-02) moved here from story 20.1.
- Decision: 2026-12-14 (Decision Z4). Visible on its own; its console checks run on a PostgreSQL connection with the mocked Npgsql driver, not on the fake pack, which stays a unit-test seam.
- Decision: 2026-12-14 (Decision P4, user). The columns table shows no sensitivity field; data sensitivity and masking are deferred.
- Decision: 2026-12-14 (architect r16; source: [08 App frame](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#app-frame-navigation-and-home-r1) Schema entry row). The Schema navigation entry opens the connection chooser `/schema`, which replaces story 17.2's "Arrives in U4 — Schema" empty state in this slice; this story owns the chooser and its "No connection yet" state.
- Risk: low — a display error misleads a developer but changes no data and every value is also readable from the API.
