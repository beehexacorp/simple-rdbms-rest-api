# SQL injection evidence

The SQL Analysis adapter reports versioned pattern matches and provenance-backed structural evidence. It can distinguish a matching pattern, missing evidence and a proven prohibited operation through the [shared API](../dialect-parser/api-contract.md) and [CRUD evaluator](../dialect-parser/crud-security-profile.md).

The [technique catalogue](techniques-and-rules.md) describes supported evidence and research gaps. The [adapter conformance protocol](../dialect-parser/adapter-conformance.md) links the offline synthetic grammar and policy fixtures. Each fixture has a defined dialect, interpretation boundary and expected result. Use the fixture types and reason codes in the protocol when adding new cases.
