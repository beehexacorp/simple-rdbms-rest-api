---
id: 2
type: story
title: "Operators navigate every planned page of the console"
parent: epic-gw-u1-console-shell-and-health
covers: ["E01-REQ-03"]
okrs: []
invariants: ["INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/09-structure-fsd-ddd.md"]
after: [1]
refined: true
hitl: false
risk: low
---

# Operators navigate every planned page of the console

## Description

An operator clicks through the navigation to every planned console page: Setup, Connections, Schema, Playground, Background jobs and Settings. Each page not shipped yet says which slice brings it.

## Requirements

- **E01-REQ-03 — Navigation:** The console shall show the navigation entries System, Setup, Connections, Schema, Playground, Background jobs and Settings.
- **E01-REQ-03 — Open page:** WHEN an operator clicks a navigation entry, the console shall open that entry's page at its route.
- **E01-REQ-03 — Empty state:** WHILE a page's slice has not shipped, the console shall show an empty state "Arrives in U<n> — <page>".

## Invariants & Boundaries

- Binding invariants: INV-24 (console design)
- Must not change: the app frame, BFF routes and health card of story 17.1.
- Out of scope: the setup page and the Settings page content (U2); page content of later slices.
- Out of scope (Product Roadmap, Decision Z2): a system-mode bar or switch and an MCP install entry.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E01-REQ-03 navigation | Console home | Entries System, Setup, Connections, Schema, Playground, Background jobs and Settings are shown, and no other entry | Playwright |
| E01-REQ-03 open page | Click each entry | Each page opens at its route from design 08 Pages; the Schema entry opens `/schema` | Playwright |
| E01-REQ-03 empty state | Open each page not shipped in U1 | The page names its slice, for example "Arrives in U3 — Connections", "Arrives in U8 — Background jobs" | Playwright |
| INV-24 | steiger and `design-system.mjs check` over the new pages | Both pass; the pages use only `@beehexa/shadcn-vue` components | CI |

Verify: Open the console through the BFF and click every navigation entry: each page opens, and each page not shipped yet says "Arrives in U<n> — <page>", for example "Arrives in U3 — Connections".

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u1-console-shell-and-health/epic-gw-u1-console-shell-and-health.md
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#app-frame-navigation-and-home-r1), sections Pages, App frame, navigation and home (R1)
- design — [09-structure-fsd-ddd.md](../../../../arch-data-gateway/detail-design/09-structure-fsd-ddd.md#frontend-fsd), section Frontend FSD
- architecture — [arch-data-gateway.md](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), section Delivery slices (U1 row)
- related — [story 17.1](story-open-console-through-bff-and-see-gateway-health.md) provides the app frame
- related — [story 18.4](../../epic-gw-u2-system-store-and-settings/tickets/story-read-and-change-runtime-settings.md) fills the Settings page

## Notes

- Decision: 2026-12-14 (Decision N3, re-slice). This story holds only navigation and empty states; the shell, BFF and health card moved to story 17.1.
- Decision: 2026-12-14 (Decisions Z2 and Z4). Retitled from "Operators navigate every planned page under the system-mode bar". The system-mode bar placeholder and the MCP install entry are on the Product Roadmap; the navigation is Setup, Connections, Schema, Playground, Background jobs and Settings (spine U1 row; 08 app frame), and empty states name the U-slice. The story stays visible on its own.
- Decision: 2026-12-14 (architect r16; source: [08 App frame](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#app-frame-navigation-and-home-r1) Schema entry row and [08 Pages](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#pages)). The Schema entry opens `/schema`, a route that needs no selected connection; in U1 it shows the empty state "Arrives in U4 — Schema". From U4 the same route lists the saved connections and opens `/connections/:id/schema` for the one picked (story 20.3).
- Decision: 2026-12-14 (user, UX basis). Screens and states come from 08 and beehexa.design (INV-24); no `DESIGN.md` or `EXPERIENCE.md`.
- Risk: low — navigation and empty states only; a mistake is visible at once and cheap to fix.
