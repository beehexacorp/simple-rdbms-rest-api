---
id: 2
type: story
title: "Learn, validate and annotate through MCP tools"
parent: "epic-gw-mcp-agent-access"
covers: ["REQ-02"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-15", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/07-mcp.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md"]
after: [1]
refined: true
hitl: false
risk: medium
---

# Learn, validate and annotate through MCP tools

## Description

Agents learn the analyzed schema, dry-run GraphQL and OData queries and write table and column notes through MCP on any connection their key allows. None of these tools opens a connection to the target database.

## Requirements

- **REQ-02 — Catalog:** WHEN an agent lists tools, the gateway shall list the nine learn, validate and annotate tools with the hints of the 07 tool catalog.
- **REQ-02 — Structured output:** WHEN a tool succeeds, the gateway shall return `structuredContent` and the same JSON as text content.
- **REQ-02 — Access first:** WHEN a tool names a connection, the gateway shall apply the key's allowlist before any other step.
- **REQ-02 — State failure:** IF the connection is unknown or not analyzed, THEN the gateway shall return `isError` with `connection-not-found` or `not-analyzed`.
- **REQ-02 — List connections:** WHEN an agent calls `rdbms_list_connections`, the gateway shall list the allowed connections with `executable` computed from the current system mode.
- **REQ-02 — Schema reads:** WHEN an agent calls a schema, search or table tool, the gateway shall answer from the current projection without hidden columns.
- **REQ-02 — Snapshot names (INV-2):** IF a tool or query names a table or column outside the current snapshot, THEN the gateway shall report `unknown-table` or `unknown-column`.
- **REQ-02 — Search:** WHEN an agent calls `rdbms_search_schema`, the gateway shall match every normalized token against table names, column names and merged descriptions.
- **REQ-02 — Search order:** WHEN the search finds matches, the gateway shall rank exact names, then name prefixes, then description matches, up to `limit`.
- **REQ-02 — Validate:** WHEN an agent calls `rdbms_validate_query`, the gateway shall return the preview of the shared dry-run use case.
- **REQ-02 — No target call (INV-15):** WHEN the gateway validates a query, the gateway shall make no call to the target database.
- **REQ-02 — Query errors:** IF the validated query is invalid, THEN the gateway shall return `valid: false` with `errors[]` and without `isError`.
- **REQ-02 — Any mode:** WHEN a connection is production in sandbox mode or has unreadable credentials, the gateway shall still validate queries on it.
- **REQ-02 — Annotate:** WHEN an agent calls an annotate tool, the gateway shall save the note through the annotation use case with author `agent`.
- **REQ-02 — Annotate race:** IF the annotation write fails with `precondition-failed`, THEN the gateway shall retry the write once.
- **REQ-02 — Agent limits:** IF annotate arguments contain `hidden` or another argument outside the tool schema, THEN the gateway shall return `isError` `validation-failed`.
- **REQ-02 — Nothing saved:** IF the gateway rejects annotate arguments, THEN the gateway shall save no annotation and no history row.
- **REQ-02 — Resources:** WHEN an agent lists resources, the gateway shall list SDL and CSDL resources for each allowed analyzed connection and both query guides.
- **REQ-02 — Resource text:** WHEN an agent reads a resource, the gateway shall return text equal to the matching tool output.
- **REQ-02 — Prompts:** WHEN an agent gets `write_query` or `document_table`, the gateway shall return steps that name `rdbms_validate_query` before any execute tool.
- **REQ-02 — No values (INV-1, INV-19):** The gateway shall return no parameter value, connection string, password or row data from these tools.

Tool input and output schemas are in [07 tool schemas](../../../../arch-data-gateway/detail-design/07-mcp.md#tool-input-and-output-schemas-r7-stories-2-and-3).

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-2 (snapshot identifiers), INV-15 (dry run), INV-19 (no secret exposure)
- Must not change: the E05 projection, dry-run and annotation use cases (call them, do not fork them).
- Out of scope: sample, execute and mutate tools (story 3); `listChanged` notifications (stateless server); deleting or reverting annotations through MCP.

## Verification

Cases run through the gateway test host and the in-process MCP client of story 1, with the SQLite in-memory store, system mode `sandbox`, analyzed fixture connections `c-sandbox` (sandbox) and `c-prod` (production) on the core fake dialect, a third connection `c-new` saved but not analyzed, and a spy on the target connection factory. No database is involved.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC2-1 (Catalog) | Key without allowlist; `tools/list` | Exactly the nine tools, each with an object `outputSchema` and the catalog hints (`rdbms_annotate_column`: readOnly false, destructive false, idempotent true, openWorld false) | MCP client test |
| AC2-2 (List connections, Access first; INV-19) | Key with allowlist `[c-prod]`; `rdbms_list_connections`; `rdbms_describe_connection` on `c-prod` | Only `c-prod`, `executable: false`, `systemMode: "sandbox"`; describe shows policy, capabilities and `snapshotVersion`, and no connection string, password or key material | MCP client test |
| AC2-3 (Schema reads, Resource text) | `rdbms_get_schema` `graphql` and `odata` on `c-prod`; `resources/read` `schema://c-prod/graphql` | `text` equals the E05 SDL and CSDL goldens; the resource text equals the tool text | MCP client test |
| AC2-4 (State failure, Access first) | `rdbms_get_schema` on `c-new`; on an unknown id; `rdbms_describe_connection` on `c-sandbox` with the AC2-2 key | `isError` `not-analyzed`; `connection-not-found`; `connection-not-allowed`; each with `structuredContent.code` | MCP client test |
| AC2-5 (Search, Search order) | Enum label "Awaiting payment" on `orders.status`; `hidden` on `orders.shipped_at`; search `"awaiting payment"`; search `"shipped"` | One match `orders.status` with `matchedOn: "description"`; no match for the hidden column | MCP client test and unit test of the ranking |
| AC2-6 (Schema reads, Snapshot names; INV-2) | `hidden` on `orders.shipped_at`; `rdbms_get_table` `orders`; `rdbms_get_table` `nope` | Columns without `internal_note` and `shipped_at`; `primaryKey ["id"]`; then `isError` `unknown-table` | MCP client test |
| AC2-7 (Validate, No target call; INV-15, INV-1) | `rdbms_validate_query` `graphql` with the 03 read example on `c-prod` in sandbox mode | `valid: true`; `sql` equals the core end-to-end golden Main SQL; parameters with names and types; no `open`, `hold` or `100` anywhere; zero target factory calls | MCP client test (factory spy) |
| AC2-8 (Validate) | `rdbms_validate_query` `odata`, `method: "PATCH"`, `query: "orders(7)"`, `body: {"status":"closed"}` | `valid: true`, `operation: "update"`, `statements` with `Main`; zero target calls | MCP client test |
| AC2-9 (Query errors, Snapshot names; INV-2) | Filter on `nope`; `query { orders(` (syntax error); `deleteOrders(filter:{})` | `isError` false each; `valid: false` with `errors[0].code` `unknown-column`; `syntax-error` with `line` and `column`; `unbounded-write` | MCP client test |
| AC2-10 (Any mode) | `c-prod` with unreadable credentials; the AC2-7 request | `valid: true` with the same SQL; zero target calls | MCP client test |
| AC2-11 (Annotate) | `annotationsVersion` 3; `rdbms_annotate_column` `orders.status` with `note: "Order state"` and one enum value | `version 1`, `annotationsVersion 4`, a new `projectionHash`; history row author `agent`; `rdbms_get_table` shows the note and the enum value | MCP client test |
| AC2-12 (Agent limits, Nothing saved) | `rdbms_annotate_column` on `orders.customer_id` with `hidden: true`; with an unknown argument `author: "user"` | `isError` `validation-failed` each; `annotationsVersion` unchanged; no history row | MCP client test |
| AC2-13 (Annotate race) | A console PATCH bumps `annotationsVersion` between the tool's read and write; `rdbms_annotate_table` `orders` | The tool retries once and succeeds; both changes are in history | MCP client test (store race hook) |
| AC2-14 (Resources, Prompts) | `prompts/list`; `prompts/get` `write_query` (`c-prod`, `graphql`, "open orders"); `resources/list` | Two prompts with their arguments; the text names `rdbms_validate_query` before `rdbms_execute_graphql`; SDL and CSDL resources for `c-sandbox` and `c-prod` (not `c-new`) and the two guides | MCP client test |
| AC2-15 (Structured output, No values; INV-19) | All cases above | Zero target opens across the story; each tool's text content parses to JSON equal to its `structuredContent`; no parameter value or connection secret in any output | Contract test |

Verify: An in-process MCP client reads the SDL, validates a query on a production connection in sandbox mode (SQL preview, no target call) and writes a column note with author `agent`; `hidden: true` from an agent returns `validation-failed`.

## References

- parent — [epic-gw-r7-mcp-and-remaining](../epic-gw-mcp-agent-access.md), section Requirements
- design — [07-mcp.md](../../../../arch-data-gateway/detail-design/07-mcp.md#tool-catalog), sections Tool catalog, Tool input and output schemas, Resources and prompts
- design — [03-graphql.md](../../../../arch-data-gateway/detail-design/03-graphql.md#dry-run-decision-2026-12-12), section Dry run
- design — [06-analyze-and-annotations.md](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md#hidden-rules), section Hidden rules
- story — [Generate GraphQL SDL and OData CSDL](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) (projection and dry run, "5.2")
- story — [Annotate tables and columns](../../../../initiative-data-gateway/tickets/epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-annotate-tables-and-columns-in-the-schema-explorer.md) (annotation use case, "5.4")

## Notes

- Decision: 2026-12-14 (Decision N3). Former S5 story 2.
- Decision: 2026-12-14 (source: 07 Input and output schemas, validate output with `valid` and `errors`). A query error is a successful tool result with `valid: false`; `isError` is kept for access and connection-state failures.
- Decision: 2026-12-14 (source: 07 Tool catalog, "Agents may not set `hidden`"). Agents write notes, examples and enum values only.
- Decision: 2026-12-14 (Decision P4, user). Data sensitivity is out of scope: no `sensitivity` field; `hidden` columns stay out of every projection.
- Decision: 2026-12-14 (sequencing). Cross-epic prerequisites: "5.2" (projection and the shared dry-run use case) and "5.4" (annotation use case).
- Risk: medium — a wrong learn or validate answer misleads agents or shows hidden columns, but these tools never touch target data.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
