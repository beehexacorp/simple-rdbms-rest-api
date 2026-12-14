---
id: 2
type: story
title: "Operators navigate every planned page under the system-mode bar"
parent: "epic-gw-r1-console-shell"
covers: ["REQ-03"]
okrs: []
invariants: ["INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/09-structure-fsd-ddd.md"]
after: [1]
refined: true
hitl: false
risk: low
---

# Operators navigate every planned page under the system-mode bar

## Description

An operator clicks through the navigation to every planned console page; each page not shipped yet says which slice brings it, and every page shows the read-only system-mode bar placeholder that E02 turns into the mode switch.

## Requirements

- **REQ-03 — Navigation:** The console shall show a navigation entry for every planned page listed in the console design.
- **REQ-03 — Open page:** WHEN an operator clicks a navigation entry, the console shall open that entry's page.
- **REQ-03 — Empty state:** WHILE a page's slice has not shipped, the console shall show an empty state that names the slice that brings the page.
- **REQ-03 — Mode bar placeholder:** The console shall show the read-only system-mode bar placeholder `—` with the hint "Switching arrives in R2" on every page.
- **REQ-03 — No mode change:** IF an operator clicks the mode bar placeholder, THEN the console shall send no request.

## Invariants & Boundaries

- Binding invariants: INV-24 (console design)
- Must not change: the app frame, BFF routes and health card of story 1.
- Out of scope: the system mode switch, the setup page and the Settings page (E02); page content of later slices.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-03 navigation | Console home | Entries System, Setup, Connections, Schema, Playground, Background jobs, Settings and MCP install are shown | Playwright |
| REQ-03 open page | Click each entry | Each page opens at its route | Playwright |
| REQ-03 empty state | Open each page not shipped in R1 | The page names its slice, for example "Arrives in R3 — Connections" | Playwright |
| REQ-03 placeholder | Open every page | The placeholder `—` and the hint "Switching arrives in R2" are visible on each page | Playwright |
| REQ-03 no mode change | Click the placeholder | The network log shows no request | Playwright (network log) |
| INV-24 | steiger and `design-system.mjs check` over the new pages | Both pass; the pages use only `@beehexa/shadcn-vue` components | CI |

Verify: Open the console through the BFF and click every navigation entry: each page opens, each page not shipped yet names the slice that brings it, and every page shows the read-only mode bar placeholder, which sends no request when clicked.

## References

- parent — [epic-gw-r1-console-shell.md](../epic-gw-r1-console-shell.md), section Requirements
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#app-frame-navigation-and-home-r1), sections Pages, App frame, navigation and home (R1), System mode switch
- design — [09-structure-fsd-ddd.md](../../../../arch-data-gateway/detail-design/09-structure-fsd-ddd.md#frontend-fsd), section Frontend FSD
- related — [story 1](story-open-console-through-bff-and-see-gateway-health.md) provides the app frame
- related — [E02 story 4](../../epic-gw-r2-system-store/tickets/story-manage-system-mode-and-settings.md) replaces the placeholder with the mode switch

## Notes

- Decision: 2026-12-14 (Decision N3, re-slice). This story now holds only navigation, empty states and the mode bar placeholder; the shell, BFF and health card moved to story 1.
- Decision: 2026-12-14 (source: design 08 Pages, R1 row). The placeholder shows `—` until E02, not the text `SANDBOX MODE`: R1 has no store and no mode endpoint.
- Decision: 2026-12-14 (user, UX basis). Screens and states come from 08 and beehexa.design (INV-24); no `DESIGN.md` or `EXPERIENCE.md`.
- Risk: low — navigation and placeholders only; a mistake is visible at once and cheap to fix.
