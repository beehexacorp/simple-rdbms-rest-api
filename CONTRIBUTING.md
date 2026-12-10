# Contributing

Thanks for helping improve Simple RDBMS RESTful API! Bug reports, docs fixes and pull requests are all welcome.

## Ground rules

- Be kind: this project follows the [Code of Conduct](CODE_OF_CONDUCT.md).
- **Security issues go to [SECURITY.md](SECURITY.md)**, never to a public issue or PR.
- Keep the project simple: a small, read-only gateway to legacy databases. Please open an issue to
  discuss large features before writing them.

## Development setup

Requirements: .NET 10 SDK, Node.js 22, and optionally a local PostgreSQL for integration tests.

```bash
# dashboard (Vue 3 + Vite)
cd src/SimpleRDBMSRestfulAPI/wwwroot/dashboard
npm ci
npm run dev            # dev server on FRONTEND_PORT, talks to the API on VITE_API_URL

# API
dotnet run --project src/SimpleRDBMSRestfulAPI     # Development: Swagger at /swagger
```

Copy `src/SimpleRDBMSRestfulAPI/.env.example` to `.env` for local settings. Never commit `.env`,
`credentials.enc`, `secret.key`, `api-key.txt` or log files (they are git-ignored).

## Tests

```bash
dotnet test src/SimpleRDBMSRestfulAPI.sln
# with PostgreSQL integration tests
TEST_POSTGRES_CONNECTION="Host=localhost;Username=postgres;Password=postgres;Database=postgres" \
  dotnet test src/SimpleRDBMSRestfulAPI.sln

cd src/SimpleRDBMSRestfulAPI/wwwroot/dashboard && npm run type-check && npx vitest run
```

Anything that touches query building, the SQL validator (`Security/`), authentication or logging
**must** come with tests. For the validator, add both the attack you are blocking and a legitimate
query that must keep working (`tests/.../ReadOnlySqlValidatorTests.cs`).

## Pull requests

1. Fork, create a branch from `master` (`fix/...`, `feat/...`, `docs/...`).
2. Keep PRs focused; update `README.MD` and `CHANGELOG.md` (under *Unreleased*) when behaviour changes.
3. Make sure CI is green (build, tests, dashboard type-check, vulnerability checks).
4. A maintainer reviews every PR; at least one approval is required to merge.

Commit messages: short imperative subject (`fix: reject stacked statements on MySQL`), with the why in the body.

## Releases

Maintainers tag `vX.Y.Z` (Semantic Versioning). The Publish workflow builds self-contained archives
for Windows, Linux and macOS and attaches them to the GitHub release; the Docker image is published to GHCR.

## License

By contributing you agree that your contributions are licensed under the [MIT License](LICENSE).
