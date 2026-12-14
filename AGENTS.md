# Agent instructions — Simple RDBMS

These rules apply to every human or AI agent working in this repository (Claude Code reads them through `CLAUDE.md`; Codex, Cursor and OMP read this file directly). Rules marked **HARD RULE** are not optional and are not traded off against speed.

## HARD RULE — Database environments come from DevOps

- Agents never install, download, start or administer database servers, containers or VMs. Preparing test databases is DevOps work and is not part of any plan or story in this repository.
- When a real-database check is needed, the user provides the DevOps-prepared environment (connection details) and designates the specific test. Until then, no real-database test runs.

## HARD RULE — Clean up after every real-database test

After a designated test runs against a DevOps-provided database, remove **everything the test created** in that database before reporting the result: rows, tables, views, schemas, users and roles, unless the user asked to keep a fixture. Report what was removed and how it was confirmed (for example, a catalog query showing the test schema no longer exists). A test is not complete until its cleanup is done and reported. Never write connection details or credentials into tracked files.

## HARD RULE — Implement from the specification; do not block on missing test environments

- Implement each dialect from its official specification and SQL syntax: quoting, parameter style, pagination clause, upsert form, type mapping and error codes.
- Verify by default with tests that need no database: unit tests, mocked drivers, and golden-SQL tests that compare the generated SQL and parameters with the dialect specification.
- A missing database environment is **not** a reason to stop or defer work. Record the claim that still needs a real database as an open item in the plan's real-database verification task and continue.
- Real-database tests are opt-in (separate test category, for example `[Trait("Category","RealDb")]`) and never run in the default test command.

## HARD RULE — Plan before code

Do not write product code until the plan for that work is complete (every story refined) and the user says to start implementation.

## Plan shape (user decisions 2026-12-14, Z2–Z5)

- **Architecture first.** Design the core pipeline and its extension points (dialect adapters as extensions) before any dialect-specific work.
- **UI/UX and functionality first.** Every slice must end with something a person can see, click and test in the console. Do not plan an epic or story that only builds code underneath with nothing visible.
- **Data gateway dialects in this plan:** 1. PostgreSQL (reference dialect), 2. Firebird. No other dialect is in this plan.
- **Roadmap, not in this plan** ([docs/ProductRoadmap.md](docs/ProductRoadmap.md)): MCP (agent access: MCP tools, API keys, install page, and the system mode and connection environment that exist only to gate MCP execution); further dialect adapters in this order: SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012 and later, SQL Server 2008; Oracle is set aside.

SQL Analysis (the SQL Safety analyzers) is a separate plan for the legacy SQL endpoints, not part of the data gateway plan (user decision 2026-12-14, revised the same day: it is not deferred). Keep it out of the gateway epics. Its plan is in [docs/ProductRoadmap.md](docs/ProductRoadmap.md#sql-endpoints); owners follow [docs/SqlEndpointUsagePolicy.md](docs/SqlEndpointUsagePolicy.md) until its controls ship.

## Repository boundaries

- The legacy REST API (`src/SimpleRDBMSRestfulAPI`) stays unchanged by the data gateway work, apart from the existing `[Obsolete]` markers.
- New data gateway code goes in `gateway/` (backend) and `console/` (frontend), as described in [docs/gateway/README.md](docs/gateway/README.md).
- Do not commit credentials, connection strings with passwords, or `.env` files with real values.
