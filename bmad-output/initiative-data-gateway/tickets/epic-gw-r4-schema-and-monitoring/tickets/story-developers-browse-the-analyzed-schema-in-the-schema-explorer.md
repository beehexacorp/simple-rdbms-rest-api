---
id: 5
type: story
title: "Developers browse the analyzed schema in the Schema explorer"
parent: "epic-gw-r4-schema-and-monitoring"
covers: ["REQ-05", "REQ-06"]
okrs: []
invariants: ["INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md"]
after: [3]
refined: true
hitl: false
risk: low
---

# Developers browse the analyzed schema in the Schema explorer

## Description

A developer opens the Schema explorer of an analyzed connection, finds tables in a searchable tree, reads their columns and sees what changed after a refresh. A connection that was never analyzed shows how to analyze it.

## Requirements

- **REQ-06 — Schema read:** WHEN the console requests `GET /api/v1/connections/{id}/schema`, the gateway shall return the current snapshot's tables and columns.
- **REQ-06 — Not analyzed (gateway):** IF the connection has no current snapshot, THEN the gateway shall answer 409 `not-analyzed`.
- **REQ-05 — List snapshots:** WHEN `GET /api/v1/connections/{id}/snapshots` is called, the gateway shall list the connection's snapshots by `version:desc` in cursor pages.
- **REQ-06 — Tree:** WHEN a developer opens the Schema explorer of an analyzed connection, the console shall list its tables and views with a search box.
- **REQ-06 — Tree markers:** The console shall mark read-only tables and tables without a primary key in the tree.
- **REQ-06 — Columns:** WHEN the developer selects a table, the console shall show each column's name, type, nullability and key.
- **REQ-06 — Not analyzed (console):** IF the gateway answers `not-analyzed`, THEN the console shall show the not-analyzed message with a **Run analyze** action.
- **REQ-06 — Refresh:** WHEN the developer clicks **Refresh (analyze)**, the console shall start an analyze run and show its status.
- **REQ-06 — Diff summary:** WHEN the refresh run succeeds, the console shall show the added, removed and changed tables in a dialog.

## Invariants & Boundaries

- Binding invariants: INV-24 (console design)
- Must not change: the analyze run and snapshot rules of story 3; the explorer is read-only until story 4 adds annotation editing.
- Handoff: story 4 merges annotations into the schema read and adds the note, enum and hidden columns, the history popover and the orphan marker; story 2 adds the SDL and `$metadata` tabs.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-06 Schema read | Connection analyzed from the normalized fixture | 200 with every table, view and column of the current snapshot | API test |
| REQ-06 Not analyzed (gateway) | Saved connection, never analyzed | 409 `not-analyzed` ProblemDetails | API test |
| REQ-05 List snapshots | List snapshots after 3 schema changes | Versions 3, 2, 1; `first=2` returns 2 items and an `endCursor` | API test |
| REQ-06 Tree, Tree markers | Open the explorer; type `ord` in the search box | Only matching tables listed; the view and the no-PK table carry the read-only and no-PK markers | Playwright |
| REQ-06 Columns | Select `sales.orders` | Columns with name, type, nullable and key | Playwright |
| REQ-06 Not analyzed (console) | Open the explorer of a never-analyzed connection | Not-analyzed message with **Run analyze**; clicking it starts a run | Playwright |
| REQ-06 Refresh, Diff summary | Fake reader adds `sales.returns`, then **Refresh (analyze)** | Run status shown; dialog lists `sales.returns` as added | Playwright |
| INV-24 | Schema explorer page | Built from `@beehexa/shadcn-vue` and tokens; steiger and the design-system check pass | CI lint |

Verify: In the console, open the Schema explorer of an analyzed connection on the fake pack, search the tree, select a table and read its columns, then click **Refresh (analyze)** after the fake schema gains a table and see it listed as added in the diff dialog; a never-analyzed connection shows **Run analyze**.

## References

- parent — [epic-gw-r4-schema-and-monitoring](../epic-gw-r4-schema-and-monitoring.md), section Requirements
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#schema-explorer), section Schema explorer
- design — [06-analyze-and-annotations.md](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md#analyze-api-data-plane), sections Analyze API (diff), Annotations API (`GET …/schema`)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md), Schema Catalog rows GetSchema and ListSnapshots
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity), Snapshot row

## Notes

- Decision: 2026-12-14 (Decision N3 re-slice). Former story 5 "Schema explorer page" now holds only the browse journey; its stepper part moved to story 3, inline annotation to story 4 and the SDL and `$metadata` tabs to story 2. The snapshot list (REQ-05) moved here from story 3.
- Decision: 2026-12-14 (Decision P4, user). The columns table shows no sensitivity field; data sensitivity and masking are deferred.
- Risk: low — a display error misleads a developer but changes no data and every value is also readable from the API.
