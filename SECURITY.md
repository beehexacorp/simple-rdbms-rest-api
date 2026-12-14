# Security Policy

## Supported versions

Maintainers triage reports against the latest [published release](https://github.com/beehexacorp/simple-rdbms-rest-api/releases) and the current default branch. Release notes identify any older versions that receive separate updates. When reporting a problem, include the exact release tag or commit so maintainers can establish which versions are affected.

## Reporting a vulnerability

Submit sensitive findings using [GitHub private vulnerability reporting](https://github.com/beehexacorp/simple-rdbms-rest-api/security/advisories/new). Include the release or commit, the affected endpoint or component, the engine and driver versions where applicable, and the observed impact. Use a disposable database and redact credentials, connection strings, and customer data.

Maintainers triage the report through the private advisory and coordinate publication with the reporter. Use public GitHub issues for regular bugs and feature requests.

## Deployment boundary

Deploy Simple RDBMS REST API on a private network for trusted operators using a VPN or tunnel. Control access to the API, Swagger, dashboard, SignalR hub, and logs at the network boundary. Use dedicated database principals with the minimum required privileges. Keep metadata provisioning credentials separate from target database credentials.

The API currently relies on this private access boundary. Its SQL filter provides limited validation. Follow the [SQL Endpoint Usage Policy](docs/SqlEndpointUsagePolicy.md) for the SQL endpoints; the [SQL Analysis](docs/ProductRoadmap.md#sql-analysis) and [SQL allowlist](docs/ProductRoadmap.md#sql-allowlist-management) plans add product controls. Request and response logs may contain sensitive data in current builds. Restrict access to log files and viewers, set a retention policy, and redact logs before sharing them. See [Service Operations](docs/ServiceOperations.md) for configuration details.
