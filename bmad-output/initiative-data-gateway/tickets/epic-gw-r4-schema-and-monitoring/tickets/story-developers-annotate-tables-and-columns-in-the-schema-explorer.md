---
id: 4
type: story
title: "Developers annotate tables and columns in the Schema explorer"
parent: "epic-gw-r4-schema-and-monitoring"
covers: ["REQ-04", "REQ-05", "REQ-06"]
okrs: []
invariants: ["INV-2", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md"]
after: [5]
refined: true
hitl: false
risk: medium
---

# Developers annotate tables and columns in the Schema explorer

## Description

A developer adds notes, enum values and hidden flags to tables and columns inline in the Schema explorer, sees who changed each one in its history and reverts a version. Annotations are searchable, and annotations whose target disappears are flagged after the next analyze.

## Requirements

- **REQ-04 — Upsert:** WHEN a bulk PATCH with a current `If-Match` names existing tables and columns, the gateway shall upsert each annotation.
- **REQ-04 — History version:** WHEN an annotation changes, the gateway shall write a history version with its author `user`, `agent` or `import`.
- **REQ-04 — New ETag:** WHEN a PATCH succeeds, the gateway shall return the new annotation-set `ETag`.
- **REQ-04 — ETag on read:** WHEN `GET …/schema` or `GET …/schema/annotations` is called, the gateway shall return `ETag: "<annotationsVersion>"`.
- **REQ-04 — Merged schema:** WHEN `GET …/schema` is called, the gateway shall merge the annotations into the snapshot's tables and columns.
- **REQ-04 — Missing If-Match:** IF a PATCH or revert carries no `If-Match`, THEN the gateway shall answer 428 `if-match-required`.
- **REQ-04 — Stale If-Match:** IF a PATCH or revert carries a stale `If-Match`, THEN the gateway shall answer 412 `precondition-failed`.
- **REQ-04 — Unknown table:** IF a PATCH names a table that is not in the current snapshot, THEN the gateway shall answer 400 `unknown-table`.
- **REQ-04 — Unknown column:** IF a PATCH names a column that is not in the current snapshot, THEN the gateway shall answer 400 `unknown-column`.
- **REQ-04 — Delete:** WHEN `DELETE …/schema/annotations/{annotationId}` names an existing annotation, the gateway shall remove it.
- **REQ-04 — Revert:** WHEN a revert names an existing version with a current `If-Match`, the gateway shall store that version as a new version.
- **REQ-04 — Unknown version:** IF a revert names an unknown version, THEN the gateway shall answer 404 `annotation-version-not-found`.
- **REQ-04 — Orphans:** WHEN an analyze run succeeds, the gateway shall set `AnnotationsValid` from the count of annotations whose table or column is missing.
- **REQ-05 — Find annotations:** WHEN `GET …/schema/annotations` carries `q` or filters, the gateway shall return only the annotations that match them.
- **REQ-05 — History listing:** WHEN `GET …/schema/annotations/{annotationId}/history` is called, the gateway shall list that annotation's versions with author, newest first.
- **REQ-06 — Annotation columns:** WHEN the developer selects a table, the console shall show each column's note, enum values and hidden flag.
- **REQ-06 — Hidden greyed:** The console shall show hidden columns greyed in the explorer.
- **REQ-06 — Inline edit:** WHEN the developer saves an inline edit, the console shall send the bulk PATCH with the current `If-Match`.
- **REQ-06 — History popover:** WHEN the developer opens an annotation's history popover, the console shall list its versions with author.
- **REQ-06 — Revert action:** WHEN the developer clicks **Revert** on a version, the console shall post the revert with the current `If-Match`.
- **REQ-06 — Conflict:** IF a save or revert answers 412, THEN the console shall reload the annotations and ask the developer to re-apply.
- **REQ-06 — Orphan marker:** The console shall mark tables that carry orphaned annotations in the tree.

## Invariants & Boundaries

- Binding invariants: INV-2 (snapshot identifiers), INV-24 (console design)
- Must not change: the snapshot content and hash (annotations never change the snapshot); the analyze rules of story 3.
- Handoff: story 2 builds the SDL and CSDL descriptions and hidden columns from these annotations and rebuilds them on every annotation change; story 3's runs gain the orphan count here.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-04 Upsert, History version, New ETag | PATCH a note on `orders.status` | 200 with a new `ETag`; history has 1 version, author `user` | API test |
| REQ-04 ETag on read, Stale If-Match | GET annotations, then PATCH with that ETag / with a stale ETag | 200 / 412 `precondition-failed` | API test |
| REQ-04 Missing If-Match | PATCH and revert without `If-Match` | 428 `if-match-required` for both | API test |
| REQ-04 Merged schema | GET `…/schema` after the PATCH | `orders.status` carries the note; the ETag equals the PATCH's | API test |
| REQ-04 Upsert (table level) | PATCH a table-level note twice on a SQLite store; other stores in the [Real-DB claims list](../../epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md) | One row (`column_name = ''`), API shows `column: null`, two history versions | API test |
| REQ-04 Unknown table (INV-2) | PATCH `nope.orders` | 400 `unknown-table` | API test |
| REQ-04 Unknown column (INV-2) | PATCH `orders.nope` | 400 `unknown-column` | API test |
| REQ-04 Delete | DELETE an existing annotation; DELETE it again | 204, then 404 | API test |
| REQ-04 Revert | Revert to version 1 | 200; history has a new version equal to version 1 | API test |
| REQ-04 Unknown version | Revert to version 99 | 404 `annotation-version-not-found` | API test |
| REQ-04 Orphans | Annotate `sales.legacy_orders`; fake reader drops that table; analyze | Run lists it in `orphanedAnnotations`; `AnnotationsValid=false/annotations-orphaned` with count 1; the annotation is kept | API test |
| REQ-05 Find annotations | `q=payment` and filter `author=agent` | Only matching agent notes | API test |
| REQ-05 History listing | History of an annotation changed 3 times | 3 versions with author, newest first, cursor page shape | API test |
| REQ-06 Annotation columns, Hidden greyed | Select a table with a note, an enum and a hidden column | Note and enum shown; the hidden column is greyed | Playwright |
| REQ-06 Inline edit, History popover | Edit a note inline and save | PATCH sent with `If-Match`; the history popover shows the new version with author | Playwright |
| REQ-06 Revert action | Click **Revert** on version 1 | Revert posted; the note shows version 1's text | Playwright |
| REQ-06 Conflict | Stub the PATCH to answer 412 | Annotations reload; a re-apply prompt is shown | Playwright |
| REQ-06 Orphan marker | After the orphan case above | `sales.legacy_orders` carries the orphan marker | Playwright |
| INV-24 | Annotation editor and history popover | Built from `@beehexa/shadcn-vue` and tokens; steiger and the design-system check pass | CI lint |

Verify: In the console, edit a column note inline twice and revert it to the first version: the history popover shows three versions with author; `q` and the author filter on the annotations list return only the matching annotations.

## References

- parent — [epic-gw-r4-schema-and-monitoring](../epic-gw-r4-schema-and-monitoring.md), section Requirements
- design — [06-analyze-and-annotations.md](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md#annotations-api-control-plane-plus-mcp-in-process), sections Annotations model, Annotations API, Hidden rules
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#schema-explorer), section Schema explorer
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), Schema Catalog rows and error registry
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity), Annotation and Annotation version rows

## Notes

- Decision: 2026-12-14 (Decision N3 re-slice). Former S2 story 2 (REQ-02/REQ-03 → REQ-04/REQ-05) plus the inline edit, history popover, revert and orphan marker of former story 5. Annotation tables ship in migration `R4_SchemaCatalog`. Orphan detection moved here from story 3 because annotations exist only from this story on.
- Decision: 2026-12-14 (Decision P4, user). The `sensitivity` field is removed from annotations and from the list filters; `hidden` stays.
- Risk: medium — annotations feed the SDL, CSDL and MCP descriptions and the hidden flag removes columns from every projection, so a wrong write misleads agents and developers.
