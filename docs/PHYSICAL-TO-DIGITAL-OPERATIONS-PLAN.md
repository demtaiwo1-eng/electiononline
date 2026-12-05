# ONEC physical-to-digital election operations plan

## Product direction

ONEC begins with the contemporary, legally prescribed physical election process. It does not replace polling units, paper ballots, BVAS, Form EC8A, IReV, collation centres, INEC officers or statutory authorities. It provides a coordinated digital monitoring, reporting, evidence, logistics and escalation layer around those processes.

ONEC is an independent platform unless and until a written agreement and approved technical interface authorise a formal integration. It must not imply INEC affiliation, official accreditation, access to BVAS, or authority to publish statutory results.

## Why this is needed

INEC's Election Technologies Handbook (2015–2025) describes the Election Monitoring and Support Centre (EMSC) as a consolidated command dashboard. It notes that previously separate tools caused fragmented information, slower coordination and difficulty tracking personnel and materials. The integrated EMSC was intended to improve national, state and LGA situational awareness and rapid response.

Sources:
- INEC, *Innovations in Electoral Technology: 2015–2025*, EMSC section: https://wp1.inecnigeria.org/wp-content/uploads/INEC-Election-Technologies-Handbook.pdf
- INEC, Regulations and Guidelines for the Conduct of Elections (2026): https://inecnigeria.org/elections/guidelines
- Electoral Act 2026, section 60: https://nass.gov.ng/documents/download/11248#page=29
- Yiaga Africa mock-election observations, 28 November 2026, reported by Premium Times: https://www.premiumtimesng.com/news/top-news/928643-2027-yiaga-flags-bvas-malfunctions-47-ward-gap-in-inecs-mock-election-exercise.html
- BusinessDay report on mock-election logistics, upload and connectivity concerns: https://businessday.ng/politics/article/yiaga-africa-flags-late-arrival-of-officials-upload-failures-data-gaps-in-nationwide-inec-mock-exercise/
- Punch report on connectivity and real-time upload constraints: https://punchng.com/poor-connectivity-major-obstacle-to-real-time-result-uploads-inec/
- Guardian report on physical Form EC8A remaining primary where transmission fails: https://guardian.ng/news/physical-result-sheets-will-prevail-if-e-transmission-fails-inec/

## Digital coverage of physical operations

| Physical operation | ONEC digital support | Required evidence / controls |
|---|---|---|
| Staff deployment | Assignment roster, check-in, delay/absence and replacement workflow | Approved staff identity, supervisor confirmation, timestamps |
| Polling-unit opening | Readiness checklist for staff, accessibility, materials, equipment and opening status | Official unit code, factual observation, supporting evidence |
| BVAS/device support | Fault ticket, device reference, escalation, repair/replacement status | No remote control of BVAS; no collection of voter biometrics |
| Materials dispatch | Manifest, custodian, dispatch, transit, receipt, shortage and return | Custody handoffs, quantities, authorised sign-off |
| Network outage | Carrier status, power status, offline report queue and retry/reconciliation | Encrypted local queue, idempotent sync, no silent overwrites |
| Result upload observation | Separate statuses for scanned, upload attempted, received, visible, reviewed and officially accepted | Source timestamps, original document provenance; do not treat ONEC as IReV |
| Physical result forms | Evidence reference and transcription/reconciliation workflow | Signed/stamped EC8A remains controlling under applicable law where transmission fails |
| Incident response | Report, triage, assign, refer, resolve and close | Human review, restricted sensitive data, documented referral |
| Official communications | Approved notices with source, audience, expiry and correction history | Authorised publisher; anti-impersonation checks |
| Post-election | Materials return, unresolved incidents, evidence retention and audit | Retention schedule, access review, independent audit |

## Command workspaces

1. National operations room: national situation view, escalations, cross-state coordination and service health.
2. State operations desk: state readiness, LGA status, state logistics and unresolved incidents.
3. LGA operations desk: local team coordination, polling-unit readiness and exception handling.
4. Polling-unit field workspace: approved checklists, factual reports, device support requests and materials receipts.
5. Personnel desk: roster, assignment, training, check-in, absence and replacement.
6. Logistics desk: inventory, manifest, dispatch, chain of custody, receipt and return.
7. Connectivity desk: carrier outages, power failures, offline queues and reconciliation.
8. Incident desk: safety, procedural, technical, logistics and misinformation cases.
9. Communications desk: source-verified notices, corrections and audience acknowledgements.
10. Audit and assurance desk: immutable server-side audit, access reviews, evidence provenance and release-gate status.

## Core operational workflow

1. A field user signs in with MFA and an approved role.
2. The user selects an official jurisdiction and polling-unit reference from a verified master dataset.
3. The user records a factual observation, event time and optional evidence reference.
4. The system assigns a unique client event ID and stores the record in an encrypted offline queue if the network is unavailable.
5. On reconnection, the client retries idempotently; duplicate submissions are rejected or reconciled without overwriting the original.
6. The relevant supervisor receives a scoped task and reviews the report.
7. High-priority cases are escalated to the responsible desk with acknowledgement and deadline.
8. A resolution is recorded with evidence and an audit event.
9. Public dashboards expose only reviewed, non-sensitive summaries with clear source and status labels.

## Dashboard status vocabulary

Use distinct states; never collapse them into a generic green "complete" badge:
- Not scheduled
- Planned
- Dispatched
- In transit
- Arrived
- Checked / verified
- Delayed
- Blocked
- Reported
- Under review
- Referred
- Resolved
- Closed
- Not connected / stale data

Each dashboard must show the last successful synchronisation, source, jurisdiction coverage, freshness and whether data is official, independently observed, or simulated.

## Security and privacy requirements

- MFA for privileged and operational accounts; least privilege and jurisdiction-scoped RLS.
- No public exposure of staff personal details, precise live staff locations, security deployment plans or sensitive incident evidence.
- No routine collection of voter biometrics, ballot choices or identity-to-choice mappings.
- No camera-based voter coercion checks and no automated rejection of a voter.
- Server-side audit writes only; append-only audit history; signed evidence hashes and chain-of-custody metadata.
- Malware scanning and file-type/size validation before evidence is made available to reviewers.
- Rate limits, abuse detection, API authentication, secrets management and independent penetration testing.
- Offline data encrypted at rest on managed devices; remote wipe and device binding require legal/privacy review.
- AI may assist with OCR, translation, duplicate detection and anomaly triage. It must not decide voter eligibility, determine winners, declare results, or autonomously label allegations as facts.

## Legal and results boundary

The Electoral Act 2026 and INEC procedures govern the official process. ONEC is an auxiliary monitoring and evidence system. In particular:
- Do not accredit voters or issue voter credentials.
- Do not operate BVAS or IReV without formal written authorisation and approved interfaces.
- Do not replace the prescribed ballot or paper result form.
- Do not claim an observer transcription is an official result.
- Preserve the statutory distinction between an electronic upload and the legally controlling paper record where transmission failure rules apply.
- Do not publish a result as official unless it is traceable to an authorised INEC publication and its status is labelled accurately.

## Release gates

Legal approval, data protection impact assessment, approved role matrix, dedicated database, RLS tests, evidence scanning, append-only audit, offline/retry tests, recovery exercise, penetration test, independent review, accessibility checks and full election simulation are mandatory before operational use.

## Implementation status

The public dashboard repository now contains an operations-command preview module. Its entries are session-only and are not transmitted or persisted. The backend repository contains a proposed SQL migration for operational tables and scoped policies. That migration has not been applied to a hosted database and must be tested in an isolated ONEC Supabase project before use. No INEC integration is connected.
