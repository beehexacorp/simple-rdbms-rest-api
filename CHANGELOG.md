# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/) from v0.1.0 on (earlier builds were tagged `release-YYYYMMDD.N`).

## [Unreleased] – planned as v0.1.0

### Security
- **API key authentication** on every endpoint, the dashboard and the log stream (`RDBMS_API_KEY`,
  or a generated `api-key.txt`). Previously the API had no authentication.
- **Read-only query enforcement** replaces the old regex filter, which could be bypassed (stacked
  statements, comments, `DELETE`/`TRUNCATE`/`UPDATE`, writable CTEs, dynamic SQL…). Queries must be a
  single `SELECT`; a dialect-aware lexer and, for SQL Server, Microsoft's T-SQL parser check them.
  PostgreSQL and MySQL queries run in a read-only transaction.
- Command timeout, row limit (`X-Result-Truncated`), rate limiting and a 1 MB request limit.
- Insert/update/delete row endpoints are **off by default** (`RDBMS_API_ENABLE_WRITES`); column names
  are validated (they were injected unescaped).
- Request/response bodies and connection strings are no longer written to the logs by default.
- Stored connection strings use AES-256-GCM (was AES-CBC with a zero IV keyed by the machine id);
  existing data is re-encrypted on startup.
- Swagger is off outside Development; security headers added; Docker image runs as non-root.
- Removed hard-coded registry credentials from the workflows (#17 and follow-up).

### Changed
- Targets **.NET 10** (LTS). Release archives are self-contained.
- Builds from nuget.org only; the private `hexasync.*` packages are no longer needed.
- A PostgreSQL metadata database is only needed in `MULTITENANT` mode.
- `MySql.Data` (GPL) replaced by `MySqlConnector` (MIT); AutoMapper removed.
- Dashboard: Vite 7, `@msgpack/msgpack` instead of `msgpack-lite`, API-key sign-in.
- Error responses use proper status codes (401, 403, 404, 422, 429, 501) and include a `traceId`.
- Data files (`credentials.enc`, `secret.key`, `api-key.txt`, logs) go to `RDBMS_API_DATA_DIR`.

### Added
- Test suite (xUnit + PostgreSQL integration tests) and CI on every pull request.
- Docker image on GHCR, OpenAPI spec in `docs/openapi.json`, community files.

### Breaking
- Clients must send `X-API-Key`.
- Queries that are not a single `SELECT` return `422`.
- Row write endpoints return `403` unless enabled.

## Earlier builds

`release-0.0.1` (2024-11-26) to `release-20260228.2` (2026-02-28): date-tagged builds without
release notes. See the [commit history](https://github.com/beehexacorp/simple-rdbms-rest-api/commits/master).
