# SQL Endpoint Usage Policy

**Answer first.** Use the SQL endpoints only in a private deployment, for parties the owner trusts. Control every query they run: do not let any caller send any SQL, and have a person review each query against its purpose before it is used in production.

This policy applies to `POST /api/sql/{connectionId}/query` of the Simple RDBMS REST API ([Raw SQL Query](DatabaseAccess.md#raw-sql-query)). It complements the [deployment boundary](../SECURITY.md#deployment-boundary).

## Why this policy exists

The SQL endpoints send caller-supplied SQL text to the target database:

- The API has no built-in application authentication.
- Its SQL filter does not reliably enforce a CRUD-only boundary.
- The route name and parameters give no read-only or full parameterization guarantee.

So the product cannot decide by itself which SQL is safe. The owner makes that decision through who may call the endpoints and which queries they may send. The planned controls in the [Product Roadmap](ProductRoadmap.md#sql-endpoints) move these decisions into the product.

## Rule 1 — Use the product privately, with trust

| Allowed | Not allowed |
|---|---|
| An internal team uses the product inside the organization's private network. | Exposing the endpoints on the public internet. |
| An owner (for example, consumer A) installs the product and exposes a connection to a third party that the owner trusts, through a VPN or tunnel. | Open use, where any caller can reach the endpoints. |

The owner is responsible for every party that can reach the endpoints. Give each target connection a database principal with the minimum privileges it needs.

## Rule 2 — Control the queries

1. Keep a defined list of the queries each consumer uses, with the business purpose of each query.
2. Before a query is used in production, a person reviews its SQL text against its purpose: tables touched, operation (read, insert, update or delete), filter and expected row count.
3. Review a query again whenever its SQL text or purpose changes.
4. Do not let consumers compose arbitrary SQL at run time. Bind values through the request's `params` object; do not build SQL text from user input.
5. Review request history regularly for queries that are not on the list ([Dashboard and Request History](ServiceOperations.md#dashboard-and-request-history)). Request and response logs can contain sensitive data; restrict who can read them.

## Owner checklist

| Check | Done when |
|---|---|
| Private access | The endpoints are reachable only through the private network, VPN or tunnel, by trusted parties. |
| Least privilege | Each target connection uses a dedicated database principal with only the privileges its queries need. |
| Query list | Every production query is listed with its consumer and purpose. |
| Review | Every listed query has a recorded review by a person. |
| Monitoring | Someone checks request history for unlisted queries. |

## Planned product controls

Prepare queries now for [SQL Analysis](ProductRoadmap.md#sql-analysis): bind every value through `params`, use literals only as row counts and offsets (for example `LIMIT 10`), and give every UPDATE and DELETE a WHERE clause. A query that breaks these rules will be rejected once the control ships, and its owner fixes the query.

The [Product Roadmap](ProductRoadmap.md#sql-endpoints) lists the controls that will enforce this policy in the product: [SQL Analysis](ProductRoadmap.md#sql-analysis), [SQL Allowlist Management](ProductRoadmap.md#sql-allowlist-management), [Query Blocking and Suspension](ProductRoadmap.md#query-blocking-and-suspension), [Rate Limiting](ProductRoadmap.md#rate-limiting), [Query Telemetry](ProductRoadmap.md#query-telemetry), [Monitoring](ProductRoadmap.md#monitoring) and [Beehexa IAM Integration](ProductRoadmap.md#beehexa-iam-integration).
