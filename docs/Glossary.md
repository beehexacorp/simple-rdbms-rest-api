# Glossary

Use this glossary to read the Simple RDBMS documentation and plans with the same meaning for each term. It covers the legacy REST API, the planned data gateway, SQL Analysis and the planning vocabulary in `bmad-output/`. Back to the [documentation index](README.md) or the [project README](../README.md).

| Term | Meaning in this repository |
|---|---|
| Legacy REST API | The available service in `src/SimpleRDBMSRestfulAPI`. Its controllers are marked obsolete for new integrations, but they stay supported and unchanged by the data gateway work. |
| Data gateway | The planned .NET 10 service in `gateway/` with a Vue console in `console/`. It serves single-table reads and writes through GraphQL and OData and never accepts raw SQL. |
| Target database | A relational database a caller wants to inspect or query. |
| Metadata database | The PostgreSQL database that stores saved connections in `MULTITENANT` mode. Its privileges and lifecycle are separate from each target database. |
| Connection | A saved target engine type and connection string. The service encrypts the connection string when it saves it. |
| `connectionId` | The GUID the API returns when it saves a connection. Every data route takes it in the path, for example `/api/sql/{connectionId}/query`. |
| Running mode | `RUNNING_MODE`: `ON_PREM` (default, file storage) or `MULTITENANT` (metadata database). |
| Entity query | `POST /api/entity/{connectionId}/query`: the server builds the SQL from a table name, fields, conditions and parameters. |
| Raw SQL endpoint | `POST /api/sql/{connectionId}/query`: the caller sends SQL text. Governed by the [SQL Endpoint Usage Policy](SqlEndpointUsagePolicy.md). |
| SQL filter | The current regex check the API runs on SQL before execution. It rejects some patterns but does not enforce a CRUD-only boundary. |
| GraphQL | A query language over HTTP. The data gateway serves it at `/graphql`, with `filter` and `orderBy` arguments. |
| OData | An OASIS REST standard for querying and changing data. The data gateway serves it at `/odata`, with `$metadata` (CSDL) describing the schema. |
| SDL, CSDL | The schema documents the data gateway generates: GraphQL Schema Definition Language and the OData Common Schema Definition Language. |
| BFF | Backend for frontend. The data gateway console reaches the gateway through the `hexasync.bff` proxy. |
| Dialect | One database engine's SQL language and version. The data gateway adds each one as a dialect pack; SQL Analysis adds each one as a dialect package. |
| Keyset (cursor) pagination | Paging by the last row's sort-key values, carried in a signed cursor, instead of an offset. The data gateway uses it so a page sequence returns each row exactly once. |
| Dry run | A data gateway request with `X-Dry-Run: true`. It returns the generated SQL and parameters without calling the target database. |
| SQL Analysis | The planned framework that parses SQL text into a syntax tree (AST) per dialect so security rules inspect facts, not raw text. Also called SQL Safety. |
| CRUD profile v2 | The SQL Analysis policy: only SELECT, INSERT, UPDATE, DELETE and transaction control; every runtime value bound as a parameter; literals only as row counts and offsets; every UPDATE and DELETE has a WHERE. [Profile](../dialect-parser/crud-security-profile.md) |
| MCP | Model Context Protocol. Planned agent access to the data gateway, now on the product roadmap. |
| RealDb test | An opt-in test (`[Trait("Category","RealDb")]`) that runs only on a DevOps-provided database the user designates, never in the default test command, and removes everything it created. |
| BMAD initiative, epic, story, spike | The planning hierarchy in `bmad-output/`. An initiative is one plan with a master document; an epic is a deliverable slice; a story is one buildable ticket; a spike is a time-boxed question. Tickets are referenced as `<epic id>.<entry id>`, for example `17.1`. |
| Refined, wave, critical path | Refined (`refined: true`) means the ticket is Approved for building. A wave is the set of tickets that become ready together. The critical path is the longest chain of dependent tickets. |
| Decision ids | Labels such as Z1–Z8 and O4 that record a dated user or team decision. The plans' decision logs define each one. |
