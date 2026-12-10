# Changelog

[GitHub Releases](https://github.com/beehexacorp/simple-rdbms-rest-api/releases) records published changes by release tag.

## Unreleased

### Added

- A PostgreSQL demo with a read-only target account and an end-to-end smoke check.
- Pull request checks, backend tests, contribution guidance, and private vulnerability reporting instructions.

### Changed

- The API builds on .NET 10 from NuGet.org. The dashboard uses Node.js 22 and the committed npm lockfile.
- `ON_PREM` starts with file-backed registration storage. `MULTITENANT` initializes the PostgreSQL metadata database at startup.
- New releases package the dashboard with the application and test each platform archive before publishing.
- The container workflow scans the candidate image before publishing its versioned GitHub Container Registry image.
