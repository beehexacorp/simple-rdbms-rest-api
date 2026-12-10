# Security Policy

## Supported versions

Only the latest release receives security fixes. Please upgrade before reporting an issue.

## Reporting a vulnerability

**Please do not open a public issue for security problems.**

Report privately through GitHub: go to the repository's **Security** tab and choose
**Report a vulnerability** (private vulnerability reporting). If you cannot use GitHub, email
**hello@beehexa.com** with the subject `SECURITY: simple-rdbms-rest-api`.

Please include:

- the version or commit you tested,
- the database engine and version,
- steps to reproduce, and the impact you expect.

What to expect:

- acknowledgement within **3 business days**,
- an initial assessment within **10 business days**,
- a fix or mitigation plan for confirmed issues, coordinated with you before public disclosure,
- credit in the release notes if you want it.

## Deployment guidance

This service runs SQL against your database. Its safety depends on how you deploy it:

- connect with a **read-only database user** that can only read the tables you intend to expose,
- do not expose it directly to the internet; put it behind an authenticated tunnel or reverse proxy,
- keep the application folder (logs, `credentials.enc`) readable only by the service account.
