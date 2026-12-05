# ONEC authorised API gateway and results trust model

## Purpose

ONEC is an interoperability and assurance layer around the legally authorised election process. The gateway is designed to exchange data with INEC only after written authorisation, approved scope, security review, credentials and interface documentation have been supplied by INEC.

No public INEC API specification or credentials were identified in the reviewed public INEC EMSC materials. EMSC access is described as internal INEC access with integration to INEC systems. Therefore the current integration registry remains service-role managed and all external connectors remain disabled by default.

## Connector lifecycle

1. not_authorised: no connection; no polling or API calls.
2. application_pending: written request submitted; sandbox access not yet approved.
3. authorised_sandbox: approved test endpoints and synthetic/test data only.
4. authorised_production: explicit production scope, named owner, approved credentials and signed security review.
5. suspended / revoked: credentials disabled, ingestion stopped, incident and audit records retained.

A connector may never promote itself to a higher state. Changes require two-person approval by legal/compliance and security administrators. Secrets live in a managed secret store, never in SQL rows, Git, browser code or logs.

## API gateway controls

- TLS 1.2+ (prefer TLS 1.3), strict certificate validation and mTLS where the partner supports it.
- OAuth 2.0 client credentials or signed service assertions only where agreed by the partner; short-lived scoped tokens.
- Request signing (for example JWS) with key rotation, key identifiers, timestamp, nonce and replay window.
- HMAC or digital signature verification over the exact canonical payload bytes before parsing.
- SHA-256 payload digest, immutable receipt ID, source event ID and idempotency key.
- Strict allow-listed schemas and versioned API contracts; reject unknown critical fields and malformed values.
- Per-source rate limits, quotas, network allowlists where feasible, WAF, anomaly alerts and circuit breakers.
- No credential, token, biometric, voter identity, ballot choice or secret material in application logs.
- Quarantine all failed signatures, unexpected schemas, duplicate identifiers, impossible timestamps and scope violations.
- No silent overwrite. Corrections are new submissions linked to the original with an explicit supersession event.

## Data classes must remain distinct

- physical_ec8a: image/digital evidence of the signed and stamped physical result form.
- inec_irev_copy: copy received from an authorised IReV interface or public official publication.
- official_certified_record: certified record obtained through an authorised process.
- observer_report: independent observer's transcription/observation.
- party_agent_copy: copy held by a party agent.
- manual_transcription: data entry derived from a source document.

These categories must never be merged into one undifferentiated "result". A result's provenance and legal status must remain visible in all dashboards and exports.

## Result validation pipeline

1. Authenticate connector and verify its approved scope.
2. Verify signature/certificate, timestamp, nonce and replay protection.
3. Store a receipt with a SHA-256 digest and immutable external identifiers.
4. Validate schema, election ID, official geography and polling-unit reference against a verified master dataset.
5. Validate numeric constraints: non-negative totals; candidate totals sum to valid votes; valid + rejected votes do not exceed votes cast; votes cast do not exceed accredited voters; accreditation does not exceed registered voters where authoritative register counts are available.
6. Compare the electronic result with the associated EC8A evidence, official IReV record, agent copies and independent observer submissions where available.
7. Detect duplicates, changed payloads for the same source event, impossible timestamps, missing units, repeated document hashes, unexpected candidate identifiers and arithmetic anomalies.
8. Route all mismatches and critical findings to a human review queue. A flag is an alert, not proof of fraud.
9. Preserve every decision, reviewer, reason, evidence reference and timestamp.
10. Create a versioned reconciliation snapshot. A new correction creates a new snapshot; it never erases a previous one.

## Acceptance and publication rules

A payload is not accepted simply because an API returned HTTP 200 or its hash is valid. The system uses separate statuses:

- Received: bytes received.
- Source authenticated: origin/signature verified.
- Structurally valid: schema and geography pass.
- Arithmetic passed: numeric invariants pass.
- Evidence matched: related source evidence is consistent.
- Human reviewed: authorised reviewer assessed exceptions.
- Officially confirmed: confirmed through an authorised official source/process.
- Published non-official: ONEC publishes a clearly labelled independent reconciliation view.

No automatic rule may convert a physical form, observer report or API copy into a statutory declaration. Only the legally empowered election authority can make official collation and declaration decisions.

## Reconciliation model

At polling-unit level, keep each source record as a separate immutable submission. Compare candidate totals, accreditation, votes cast, valid votes, rejected votes and cancelled votes. Differences generate findings with severity and supporting evidence.

At ward, LGA, state and national levels, aggregate only a defined set of reviewed submissions. Each snapshot stores:
- exact included submission IDs;
- excluded and unresolved record counts;
- calculation/version identifier;
- source coverage and freshness;
- snapshot digest;
- reviewer and approval trail;
- official/non-official status label.

Never fill missing polling units with zero. Missing, cancelled, not reported and zero-vote results are different states. Do not silently discard duplicate or conflicting sources; quarantine and review them.

## External API sharing

ONEC can expose its own partner API to authorised stakeholders with:
- scoped, read-only endpoints for approved datasets;
- a documented OpenAPI contract and versioning policy;
- partner-specific credentials and rate limits;
- signed webhook notifications;
- audit logs and revocable credentials;
- no exposure of personal voter data, ballot choices, privileged incident reports or internal security telemetry.

Public API responses must carry source, timestamp, jurisdiction, provenance class, validation status, and a non-official/official label. Public access must never reveal private operational or security-sensitive information.

## Nigeria legal boundary

The Electoral Act 2026 section 60(3) requires electronic transmission to IReV after the prescribed Form EC8A is completed and signed/stamped; it also provides that the signed/stamped physical Form EC8A remains the primary source for collation and declaration when communication failure makes transmission impossible. ONEC must preserve that distinction and must not claim that its database supersedes the Commission's process.

Sections 50 and 60 and INEC's current Regulations and Guidelines govern the authorised voting, counting and transmission procedures. ONEC must not run a parallel ballot or voter accreditation process in an INEC election without explicit legal authority and written Commission approval.

## Voting subsystem boundary

A separate voting subsystem may be prototyped only in a sandbox until legal authority and independent certification exist. In an INEC election, ONEC must not issue voter credentials, collect marked ballots, or represent a remote ballot as an official vote without explicit legal authorisation. Any future remote-voting mode requires jurisdiction-specific law, threat modelling, end-to-end verifiability, ballot secrecy, coercion-risk assessment, independent certification and a non-digital alternative where required.

## Release gates

- Written API access approval and documented scope from the system owner.
- Legal review of data-sharing basis, roles, retention and publication.
- DPIA and privacy/security threat model.
- Sandbox conformance tests with synthetic records.
- Cryptographic verification and key rotation tests.
- Replay, duplicate, tampering, malformed payload and outage tests.
- RLS, least-privilege and service-role isolation tests.
- Independent penetration test and remediation.
- Reconciliation test vectors and full mock-election simulation.
- Disaster recovery, immutable audit and rollback exercises.
