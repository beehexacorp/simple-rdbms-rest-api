---
id: 4
type: story
title: "Developers annotate tables and columns in the Schema explorer"
parent: epic-gw-u4-analyze-and-annotate-postgresql
covers: ["E04-REQ-05", "E04-REQ-02", "E04-REQ-03"]
okrs: []
invariants: ["INV-2", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md"]
after: [3]
refined: true
hitl: false
risk: medium
---

# Developers annotate tables and columns in the Schema explorer

## Description

A developer adds notes, enum values and hidden flags to tables and columns inline in the Schema explorer, sees who changed each one in its history and reverts a version. Annotations are searchable, and annotations whose target disappears are flagged after the next analyze.

## Requirements

- **E04-REQ-05 — Upsert:** WHEN a bulk PATCH with a current `If-Match` names existing tables and columns, the gateway shall upsert each annotation.
- **E04-REQ-05 — History version:** WHEN an annotation changes, the gateway shall write a history version with its author `user` or `import`.
- **E04-REQ-05 — New ETag:** WHEN a PATCH succeeds, the gateway shall return the new annotation-set `ETag`.
- **E04-REQ-05 — ETag on read:** WHEN `GET …/schema` or `GET …/schema/annotations` is called, the gateway shall return `ETag: "<annotationsVersion>"`.
- **E04-REQ-05 — Merged schema:** WHEN `GET …/schema` is called, the gateway shall merge the annotations into the snapshot's tables and columns.
- **E04-REQ-05 — Missing If-Match:** IF a PATCH or revert carries no `If-Match`, THEN the gateway shall answer 428 `if-match-required`.
- **E04-REQ-05 — Stale If-Match:** IF a PATCH or revert carries a stale `If-Match`, THEN the gateway shall answer 412 `precondition-failed`.
- **E04-REQ-05 — Unknown table:** IF a PATCH names a table that is not in the current snapshot, THEN the gateway shall answer 400 `unknown-table`.
- **E04-REQ-05 — Unknown column:** IF a PATCH names a column that is not in the current snapshot, THEN the gateway shall answer 400 `unknown-column`.
- **E04-REQ-05 — Delete:** WHEN `DELETE …/schema/annotations/{annotationId}` names an existing annotation, the gateway shall remove it.
- **E04-REQ-05 — Revert:** WHEN a revert names an existing version with a current `If-Match`, the gateway shall store that version as a new version.
- **E04-REQ-05 — Unknown version:** IF a revert names an unknown version, THEN the gateway shall answer 404 `annotation-version-not-found`.
- **E04-REQ-05 — Orphans:** WHEN an analyze run succeeds, the gateway shall set `AnnotationsValid` from the count of annotations whose table or column is missing.
- **E04-REQ-02 — Find annotations:** WHEN `GET …/schema/annotations` carries `q` or filters, the gateway shall return only the annotations that match them.
- **E04-REQ-02 — History listing:** WHEN `GET …/schema/annotations/{annotationId}/history` is called, the gateway shall list that annotation's versions with author, newest first.
- **E04-REQ-03 — Annotation columns:** WHEN the developer selects a table, the console shall show each column's note, enum values and hidden flag.
- **E04-REQ-03 — Hidden greyed:** The console shall show hidden columns greyed in the explorer.
- **E04-REQ-03 — Inline edit:** WHEN the developer saves an inline edit, the console shall send the bulk PATCH with the current `If-Match`.
- **E04-REQ-03 — History popover:** WHEN the developer opens an annotation's history popover, the console shall list its versions with author.
- **E04-REQ-03 — Revert action:** WHEN the developer clicks **Revert** on a version, the console shall post the revert with the current `If-Match`.
- **E04-REQ-03 — Conflict:** IF a save or revert answers 412, THEN the console shall reload the annotations and ask the developer to re-apply.
- **E04-REQ-03 — Orphan marker:** The console shall mark tables that carry orphaned annotations in the tree.

## Invariants & Boundaries

- Binding invariants: INV-2 (snapshot identifiers), INV-24 (console design)
- Must not change: the snapshot content and hash (annotations never change the snapshot); the analyze rules of story 20.1.
- Handoff: story 21.6 (U5) builds the SDL and CSDL descriptions and hidden columns from these annotations and rebuilds them on every annotation change; story 20.1's runs gain the orphan count here.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E04-REQ-05 Upsert, History version, New ETag | PATCH a note on `orders.status` | 200 with a new `ETag`; history has 1 version, author `user` | API test |
| E04-REQ-05 ETag on read, Stale If-Match | GET annotations, then PATCH with that ETag / with a stale ETag | 200 / 412 `precondition-failed` | API test |
| E04-REQ-05 Missing If-Match | PATCH and revert without `If-Match` | 428 `if-match-required` for both | API test |
| E04-REQ-05 Merged schema | GET `…/schema` after the PATCH | `orders.status` carries the note; the ETag equals the PATCH's | API test |
| E04-REQ-05 Upsert (table level) | PATCH a table-level note twice on a SQLite store; other stores in the [Real-DB claims list](../../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) | One row (`column_name = ''`), API shows `column: null`, two history versions | API test |
| E04-REQ-05 Unknown table (INV-2) | PATCH `nope.orders` | 400 `unknown-table` | API test |
| E04-REQ-05 Unknown column (INV-2) | PATCH `orders.nope` | 400 `unknown-column` | API test |
| E04-REQ-05 Delete | DELETE an existing annotation; DELETE it again | 204, then 404 | API test |
| E04-REQ-05 Revert | Revert to version 1 | 200; history has a new version equal to version 1 | API test |
| E04-REQ-05 Unknown version | Revert to version 99 | 404 `annotation-version-not-found` | API test |
| E04-REQ-05 Orphans | Annotate `public.legacy_orders`; the mocked Npgsql driver's catalog script drops that table; analyze | Run lists it in `orphanedAnnotations`; `AnnotationsValid=false/annotations-orphaned` with count 1; the annotation is kept | API test |
| E04-REQ-02 Find annotations | `q=payment` and filter `author=import` | Only matching notes imported from database comments | API test |
| E04-REQ-02 History listing | History of an annotation changed 3 times | 3 versions with author, newest first, cursor page shape | API test |
| E04-REQ-03 Annotation columns, Hidden greyed | PostgreSQL connection analyzed through the mocked Npgsql driver; select a table with a note, an enum and a hidden column | Note and enum shown; the hidden column is greyed | Playwright |
| E04-REQ-03 Inline edit, History popover | PostgreSQL connection analyzed through the mocked Npgsql driver; edit a note inline and save | PATCH sent with `If-Match`; the history popover shows the new version with author | Playwright |
| E04-REQ-03 Revert action | Click **Revert** on version 1 | Revert posted; the note shows version 1's text | Playwright |
| E04-REQ-03 Conflict | Stub the PATCH to answer 412 | Annotations reload; a re-apply prompt is shown | Playwright |
| E04-REQ-03 Orphan marker | After the orphan case above | `public.legacy_orders` carries the orphan marker | Playwright |
| INV-24 | Annotation editor and history popover | Built from `@beehexa/shadcn-vue` and tokens; steiger and the design-system check pass | CI lint |

Verify: In the console, on a PostgreSQL connection analyzed through the mocked Npgsql driver, edit a column note inline twice and revert it to the first version: the history popover shows three versions with author; `q` and the author filter on the annotations list return only the matching annotations.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u4-analyze-and-annotate-postgresql/epic-gw-u4-analyze-and-annotate-postgresql.md
- design — [06-analyze-and-annotations.md](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md#annotations-api-control-plane-plus-mcp-in-process), sections Annotations model, Annotations API, Hidden rules
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#schema-explorer), section Schema explorer
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), Schema Catalog rows and error registry
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity), Annotation and Annotation version rows

## Notes

- Decision: 2026-12-14 (Decision N3 re-slice). Former S2 story 2 plus the inline edit, history popover, revert and orphan marker of the former Schema explorer story; the annotation requirement is E04-REQ-05 and the annotation lists are E04-REQ-02. Annotation tables ship in migration `R4_SchemaCatalog`. Orphan detection moved here from story 20.1 because annotations exist only from this story on.
- Decision: 2026-12-14 (Decisions Z2 and Z4, user). Annotations stay in release 1 for humans; release 1 writes only the authors `user` and `import`, because the `agent` author belongs to the MCP annotate tools on the Product Roadmap ([06 Annotations model](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md)). Visible on its own; its console checks run on a PostgreSQL connection with the mocked Npgsql driver, not on the fake pack.
- Decision: 2026-12-14 (Decision P4, user). The `sensitivity` field is removed from annotations and from the list filters; `hidden` stays.
- Risk: medium — annotations feed the SDL and CSDL descriptions and the hidden flag removes columns from every projection, so a wrong write misleads developers and API consumers.
