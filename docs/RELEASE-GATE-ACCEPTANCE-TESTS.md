# ONEC Release-Gate Acceptance Tests

**Status:** Planned test contract. No gate is passed until evidence from a running, dedicated ONEC environment is attached.
**Applies to:** Nigeria-first deployment; country-specific rules must be separately reviewed.

## Gate status

| Gate | Current status | Required evidence |
|---|---|---|
| Legal | BLOCKED | Signed legal review, INEC/partner permissions, approved workflow scope |
| Database | BLOCKED | Dedicated project, migration run, backup and successful restore test |
| Identity | BLOCKED | MFA enforced, role approval tested, access review evidence |
| Evidence | BLOCKED | Private storage, malware scan, immutable originals, reviewer separation |
| Results | BLOCKED | Source-linked reconciliation test pack, append-only history, discrepancy review |
| Connectivity | BLOCKED | Offline queue, idempotent sync, conflict handling and degraded-network test |
| Cybersecurity | BLOCKED | Independent penetration test, remediation report, incident exercise |
| Operations | BLOCKED | End-to-end election simulation and incident drill |
| Transparency | BLOCKED | Published methodology, source provenance, corrections and independent assurance |

## 1. Legal gate
- Every enabled workflow maps to a current statute, regulation, guideline or written permission.
- The election workspace pins the applicable instrument title, version, effective date, source URL, retrieval timestamp and checksum.
- Any integration that reads or writes INEC systems has documented written authorisation and an approved API contract.
- ONEC cannot accredit voters, issue PVCs, control BVAS, collect ballots, conduct statutory collation or declare winners.
- Internet voting remains disabled for Nigeria unless a separate legal opinion and written Commission authorisation explicitly approve it.
- **Pass condition:** legal counsel signs the workflow matrix and no enabled function exceeds the approved scope.

## 2. Database gate
- Apply migrations to a dedicated ONEC Supabase project only.
- Verify schema migration history and run database policy tests.
- Confirm private storage buckets and no public access to restricted evidence.
- Create encrypted backups and perform a restore into an isolated environment.
- Verify agreed RPO/RTO targets using an observed restore, not a configuration screenshot.
- **Pass condition:** migration, isolation, backup, restore and recovery evidence are reviewed and signed off.

## 3. Identity gate
- Enforce MFA for administrators, reviewers and privileged accounts.
- New memberships begin pending; users cannot approve themselves or assign their own roles.
- National administrator membership is global and must have no jurisdiction; every other role must be jurisdiction-scoped.
- Test every role against its own jurisdiction, another jurisdiction, national data and restricted records.
- Test suspended and revoked memberships immediately lose access.
- Review privileged access periodically and record reviewer, date, outcome and remediation.
- **Pass condition:** negative access tests pass; no cross-jurisdiction leakage or self-escalation is possible.

## 4. Evidence gate
- Uploads use private storage, short-lived signed URLs, strict size/type validation and malware scanning.
- Record SHA-256, source, uploader, server timestamp, election/jurisdiction context and custody events.
- Preserve original bytes; derivatives are separately identified and linked to the original hash.
- Reviewers cannot edit the original submission, replace the file or alter the submitter identity.
- A submitter cannot approve their own evidence.
- Public summaries redact personal data and sensitive location details where necessary.
- **Pass condition:** tampering tests fail safely; chain of custody can be reconstructed; malware and access tests pass.

## 5. Results gate
- Every observation is explicitly labelled unofficial until matched against a cited official source.
- Every result record links to a source evidence item or an authoritative publication reference.
- Test arithmetic, duplicate submissions, missing forms, over-vote flags, inconsistent accreditation totals and amended records.
- Preserve submitted values; reviewers append decisions rather than rewrite source figures.
- Distinguish captured, queued, received, integrity-checked, reviewed, disputed and matched-to-official-source.
- Never infer or publish a winner from ONEC observations.
- **Pass condition:** test pack produces reproducible discrepancies and a complete immutable review history.

## 6. Connectivity gate
- Capture permitted field reports offline with encrypted local persistence.
- Generate stable client request IDs and make retries idempotent.
- Simulate intermittent connection, timeout after server commit, duplicate retry, device restart, clock drift and two-device conflict.
- Never silently discard or overwrite a conflicting record.
- Show last sync, queued count, retry state and permanent failure reason.
- **Pass condition:** no data loss or duplicate records in the agreed network-chaos test suite.

## 7. Cybersecurity gate
- Complete threat model, secure code review, dependency/secret scanning and an independent penetration test.
- Resolve all critical/high findings or document formally accepted exceptions with compensating controls and expiry.
- Test account takeover, session revocation, privilege escalation, API abuse, upload malware, IDOR, RLS bypass and audit-log tampering.
- Maintain a security incident runbook, on-call ownership, notification tree and forensic preservation process.
- **Pass condition:** independent assessor signs the report and verifies remediation retests.

## 8. Operations gate
- Simulate national, state, LGA, ward and polling-unit workflows using clearly labelled synthetic data.
- Test readiness, training, materials dispatch/receipt, device fault, delayed deployment, observer report, incident escalation and recovery.
- Run load tests and a full election-day rehearsal under degraded connectivity.
- Confirm staff training, support escalation and documented responsibilities.
- **Pass condition:** all critical journeys complete without bypassing approvals, with evidence and audit history.

## 9. Transparency gate
- Publish what ONEC does and does not do, data sources, collection methods, verification states and correction history.
- Clearly label official INEC publications versus independent observations and AI-assisted analysis.
- Publish security assessment scope, date, assessor independence, summary findings and remediation state without exposing exploitable details.
- Provide accessible privacy, retention, complaints and correction routes.
- **Pass condition:** independent reviewer confirms public claims match the tested system and no prototype feature is described as operational.

## Automated database security checks introduced by migration 202612050002

The migration adds:
- A stricter has_workspace_role function: a NULL target only matches a global national_admin membership; a jurisdiction-scoped role cannot become global.
- A scope constraint: national administrators have NULL jurisdiction; all other roles require a jurisdiction.
- Column-limited profile and review updates.
- Immutable original evidence and result-observation fields.
- Server-set reviewer identity and timestamp on review updates.
- Append-only audit-event protection against client insert/update/delete and audit-row update/delete.
- Trigger-generated audit events for jurisdiction, membership, election, candidate, polling-unit, evidence, result-observation and incident changes.

**Important:** these controls are committed as SQL but are not active until the migration is applied to the dedicated ONEC database. They have not yet been integration-tested against a live Supabase project. Database owner/service-role credentials remain highly privileged and require separate protection.