# ONEC — Election Integrity Research and Development Baseline

**Prepared:** 5 December 2026  
**Scope:** Nigeria-first deployment, designed for later jurisdiction-specific global deployments.  
**Status:** Research and engineering baseline; not an INEC approval, certification, or operational authorisation.

## 1. Product boundary and trust promise

ONEC (Online National Election Corp.) is an independent election-operations, evidence, monitoring, civic-information and accountability platform. It is not INEC, does not exercise INEC's statutory powers, and must not present its own observations as official election results.

The product objective is to work alongside authorised electoral systems and support the full election lifecycle: pre-election readiness, election-day field operations, evidence capture, results cross-checking, incident response, post-election audit and public information.

**Trust statement:** ONEC does not promise 100% security. It must make its data provenance, permissions, decisions, system health, limitations and unresolved risks inspectable. A record is trustworthy only to the extent that its source, chain of custody, review history and status can be demonstrated.

## 2. Research findings: recurring failure modes

### 2.1 Result transmission and system availability
INEC's published explanation of the 2023 IReV upload problem described server-side errors, a large upload queue, traffic-related slowdown and devices that were switched off or outside coverage before queued uploads completed. Commonwealth observation also documented connectivity constraints and the need for offline transmission procedures.

**ONEC requirements**
- Model result lifecycle states separately: captured, locally queued, transmitted, server-received, integrity-checked, reviewed, matched to an official publication, disputed, and superseded.
- Never equate a successful HTTP response with official acceptance or legal validity.
- Use resumable, idempotent uploads; checksums; retry backoff; receipt IDs; dead-letter queues; queue-age alerts; and operator-visible recovery status.
- Preserve the original source file and every derivative; never overwrite the first submission.
- Support encrypted offline capture and later sync for authorised field users. Conflict resolution must preserve both versions and require review, never silently choose one.
- Show connectivity and service-health indicators without exposing sensitive infrastructure details.

### 2.2 Geography and reference-data quality
Recent reporting on INEC's November 2026 mock exercise described polling-unit and registration-area count differences, incorrect geography codes, BVAS faults and upload-procedure deviations.

**ONEC requirements**
- Treat official geography as versioned master data with source URL, source publication date, retrieval date, importer, file checksum and verification status.
- Validate parent-child relationships, unique official codes, expected counts, coordinate ranges and changes between official releases.
- Provide a discrepancy queue with the exact affected records and evidence.
- Never manufacture missing polling units, wards, voter counts or election results to make a dashboard look complete.
- Keep historical geography versions so that a boundary/code correction does not rewrite the context of earlier records.

### 2.3 Field operations, training and device reliability
Observers have reported device faults, delayed officials/materials, limited field connectivity, weak training and deviations from prescribed procedures.

**ONEC requirements**
- Pre-election readiness checklists and rehearsal records by state, LGA, ward and polling unit where verified source data exists.
- Device inventory, assignment, health checks, SIM/network readiness, battery/power status, fault tickets, spare-device dispatch and replacement acknowledgements.
- Training and competency records for assigned roles.
- Deployment, dispatch and receipt timestamps with supporting evidence.
- Escalation timers and named accountable owners for unresolved critical issues.
- Procedures must be configurable from the current authorised INEC manual; do not hard-code an old procedure as law.

### 2.4 Privacy and sensitive data
A December 2026 investigative report raised concerns about electoral bodies' public privacy safeguards, data-protection governance and handling of voter and biometric information.

**ONEC requirements**
- Complete a Data Protection Impact Assessment before processing any high-risk personal data.
- Collect the minimum personal information needed for the platform's independent purpose.
- Do not ingest or store INEC's voter register, fingerprints, facial templates, PVC images or other biometric data without a lawful basis, written authorisation and a separately approved architecture.
- Keep complainant identities and sensitive incident evidence in restricted stores, separate from public reports.
- Publish privacy notices, retention schedules, data-subject request routes, breach response contacts and a data-protection officer contact where applicable.
- Encrypt data in transit and at rest; rotate keys; log privileged access; and test deletion/retention controls.

### 2.5 Transparency, independent scrutiny and public confidence
The Commonwealth observer report recommended earlier, broader, transparent and multi-stakeholder testing of election technologies, including independent penetration testing and participation by field staff and civil-society experts.

**ONEC requirements**
- Publish a security assurance page with scope, audit dates, assessor independence, summary findings, remediation status and exceptions.
- Run tabletop exercises, load tests, offline drills, disaster-recovery tests and independent penetration tests before any election-critical use.
- Maintain an append-only, tamper-evident audit trail for privileged actions and evidence decisions.
- Publish methodology, data-source labels, coverage limitations and corrections.
- Allow authorised observers and party agents to submit separate observations without merging their reports into official results.
- Provide a documented appeals/dispute workflow and reviewer separation.

## 3. Legal and procedural integration matrix

The National Assembly's Electoral Act 2026 is the current statutory baseline for this project and should be reviewed alongside the latest INEC Regulations and Guidelines and operational manuals before each release.

| Legal / procedural reference | ONEC product response | Boundary |
|---|---|---|
| Act s.41 — ballot boxes and voting devices | Equipment reference register, readiness evidence and issue tracking | Does not configure or control INEC voting devices |
| Act s.43 — polling agents | Party-agent organisation and assignment records; appointment evidence and status | Does not itself appoint or accredit agents |
| Act ss.44–45 — notice, date and hours of poll | Official election calendar and change notifications with source references | INEC remains authoritative |
| Act s.47 — accreditation | Link to official voter information; operational incident capture and device-fault reporting | No independent voter accreditation or voter-register copy |
| Act s.50 — open secret ballot and Commission-determined procedure | Preserve ballot secrecy; document the authorised process version | No independent remote voting or ballot collection |
| Act s.60 — counting, prescribed result form and IReV transmission | Evidence intake, upload-status tracking where an authorised integration exists, arithmetic checks and exception reporting | Form EC8A remains the primary source where transmission fails under s.60(3); ONEC does not replace it |
| Act s.61 — recount request | Record an observer/agent's report that a recount was requested and the response | Does not order or conduct a statutory recount |
| Act s.62 — secure delivery, National Electronic Register of Election Results and collation checks | Cross-check published records and preserve source-linked comparison results | INEC maintains the statutory register; authorised officers collate and declare |
| Act ss.68–71 — publication, custody, step-by-step recording and signatures | Track publication references, document custody metadata and procedural evidence | No claim to official custody or declaration |
| Act s.74 — access to election documents | Explain official request routes and track a user's own request evidence | ONEC cannot issue certified true copies |
| Act s.146 — secrecy of ballot | Identity, casework and ballot-related data separation; no choice-linked voter profiles | Never expose or infer an individual's vote |

**Remote voting:** do not activate a production internet ballot feature in Nigeria. The Act's personal-attendance, polling-unit and secret-ballot provisions, together with Commission-determined procedures, require a formal legal interpretation and written INEC authorisation before any such subsystem can be considered. Room-camera checks cannot establish that a voter is free from coercion. Any future remote-voting research must remain a non-production simulation until lawfully approved and independently certified.

## 4. Target functional architecture

1. **Identity and access:** verified accounts, MFA/passkeys, organisation verification, scoped memberships, least privilege, time-limited privileged access and two-person approval for sensitive actions.
2. **National and state workspaces:** election calendars, jurisdictions, roles, readiness, staffing, logistics, training and controlled operational notices.
3. **Public information:** official links, voter education, polling-unit locator hand-off, election dates and clearly labelled official-source updates.
4. **Observer and party-agent workspaces:** deployments, checklists, field reports, agent copies, incident submissions and secure evidence upload.
5. **Evidence vault:** private object storage, malware scanning, file type/size validation, SHA-256 hash, metadata, chain of custody, review decisions and retention controls.
6. **Results observation and reconciliation:** separate independent observations from official-source records; compare arithmetic and source copies; surface discrepancies without declaring winners.
7. **Incident and petition management:** confidential intake, triage, severity, referral, evidence preservation, restricted access and case history.
8. **Cybersecurity operations centre:** central security event collection, alerts, account-risk review, API abuse detection, vulnerability register, incident runbooks and recovery exercises.
9. **Integration gateway:** versioned APIs, signed webhooks, allowlisted partners, mTLS where supported, rate limits, idempotency, schema validation and full integration audit logs.
10. **Public transparency:** source provenance, methodology, corrections, service availability, independently reviewed security summaries and clear disclaimers.

## 5. Security engineering controls

- Separate public web, authenticated application, integration gateway, evidence storage and audit services.
- Keep service-role/database secrets server-side only; use private storage buckets and short-lived signed upload/download URLs.
- Enforce RLS and server-side authorisation; test both positive and negative access cases for every role and jurisdiction.
- Deny by default. Do not allow a client to write audit events, approve its own evidence, grant itself roles or alter a reviewer's decision.
- Use immutable audit events with actor, action, target, timestamp, request ID, source and before/after hashes; protect the log export and retention pipeline.
- Use a separate key-management process for encryption keys and secrets; rotate and revoke credentials.
- Add rate limiting, bot controls, input validation, CSRF protection where applicable, secure headers, dependency scanning, secret scanning, SAST/DAST and software bill of materials.
- Require independent penetration testing, threat modelling, secure code review and incident-response exercises before any critical operational deployment.
- Maintain encrypted backups, point-in-time recovery where supported, tested restore procedures and a documented recovery-time/recovery-point objective.
- Treat AI as an assistant for OCR, translation, summarisation, anomaly triage and evidence indexing only. Every AI output must show its source, confidence and reviewer state. AI must never accredit voters, determine eligibility, change a result, declare a winner or close a serious incident without authorised human review.

## 6. Delivery phases and acceptance gates

### Phase 0 — legal, data and system baseline
- Obtain and version the current INEC guidelines, polling operations manual, BVAS/IReV transmission manual, forms catalogue, observer rules and relevant privacy/security policies.
- Build a legal requirements register with section, procedure, source, effective date, product impact, owner and approval status.
- Obtain official public geography and polling-unit datasets with provenance.
- Complete threat model, data inventory, DPIA and architecture review.
**Exit gate:** legal review signed; data sources documented; no unresolved critical design risk.

### Phase 1 — persistent foundation
- Deploy a dedicated ONEC Supabase project only after the correct account/organisation is connected and the project/cost is approved.
- Apply reviewed migrations; configure authentication, MFA, private storage, RLS and server-side audit.
- Add automated database policy tests and backup/restore tests.
**Exit gate:** no cross-jurisdiction data leakage; no self-approval; no client audit tampering; restore test passed.

### Phase 2 — operational workflows
- Implement national/state administration, role approvals, election cycles, official geography import, field readiness, training, logistics, observer/agent reporting, evidence vault and incident casework.
- Add offline capture/sync with idempotency and conflict review.
**Exit gate:** end-to-end user journeys pass on desktop and low-bandwidth mobile; audit trail complete; no fake seeded production records.

### Phase 3 — official-source integrations
- Integrate only through documented public datasets, official publication links or written INEC/partner authorisation.
- Add API contracts, sandbox tests, mapping/versioning, monitoring and reconciliation.
**Exit gate:** written permission where required; source-to-record traceability; replay and outage tests passed.

### Phase 4 — election simulation and independent assurance
- Conduct national-scale load simulation, degraded-network drills, cyber tabletop, failover/restore, usability/accessibility review and independent penetration testing.
- Invite civil-society, academic, disability-access and election-operations experts to review the workflows.
**Exit gate:** no open critical/high findings; residual risks accepted by accountable governance; public assurance report published.

### Phase 5 — authorised operational pilot
- Pilot only non-statutory support workflows or formally authorised integrations under a written scope.
- Do not take over accreditation, ballot casting, statutory collation or declaration.
**Exit gate:** written stakeholder authorisation, trained users, incident cover, tested recovery and independent oversight.

## 7. Current repository status and known gaps

The current dashboard is a user-interface prototype. Its own UI says the database connection is pending, and form submissions explicitly do not transmit or save data. The backend migration is a starting schema, not a deployed or tested production database.

Known gaps to close before describing ONEC as functional:
- No connected production database or authentication.
- No provisioned roles or MFA.
- No verified official LGA/ward/polling-unit dataset imported.
- No secure evidence storage, malware scanning or retention pipeline.
- No operational API integrations or INEC authorisation.
- No offline sync engine, monitoring/SOC pipeline or incident runbooks.
- No automated RLS tests, integration tests, load tests, recovery tests or independent security assessment.
- The existing schema needs a security review, including function grants/search_path, profile provisioning, membership approval, jurisdiction-scoped policy tests and append-only audit enforcement.

## 8. Research sources

### Primary law and electoral authority
- National Assembly, Electoral Act 2026 (Act No. 1, official Gazette copy): https://nass.gov.ng/documents/download/11248
- INEC, Regulations and Guidelines for the Conduct of Elections (2026), including the listed procedure for electronic transmission and collation, standard polling-unit operations, supplementary elections and IDP framework: https://inecnigeria.org/elections/guidelines

### Recent Nigerian reporting (December 2026)
- BusinessDay, Yiaga Africa flags late officials, upload failures and data gaps in INEC mock exercise (2 Dec 2026): https://businessday.ng/politics/article/yiaga-africa-flags-late-arrival-of-officials-upload-failures-data-gaps-in-nationwide-inec-mock-exercise/
- BusinessDay, INEC mock election puts 42-day repair window under pressure (2 Dec 2026): https://businessday.ng/news/article/inec-mock-election-puts-42-day-repair-window-under-pressure/
- ICIR, Voters' data at risk as INEC and state electoral commissions fall short on privacy safeguards (2 Dec 2026): https://www.icirnigeria.org/voters-data-at-risk-as-inec-state-electoral-commissions-fall-short-on-privacy-safeguards-report/
- Punch, SERAP asks INEC to disclose BVAS/IReV mock-exercise audits (December 2026): https://punchng.com/serap-gives-inec-seven-days-to-disclose-bvas-irev-audit-reports/
- Channels Television, INEC explanation of 2023 presidential IReV upload failure (23 Feb 2024): https://www.channelstv.com/2024/02/23/why-2023-presidential-election-results-failed-to-upload-on-irev-inec/

### Independent observation and security
- Commonwealth Observer Group, Nigeria Presidential and National Assembly Elections report (2024): https://thecommonwealth.org/publications/nigeria-presidential-and-national-assembly-elections-25-february-2023
- NIST, Security Recommendations for Election Systems: https://www.nist.gov/itl/voting/security-recommendations
- NIST, U.S. Election Expert Perspectives on End-to-End Verifiable Voting Systems (27 Feb 2026): https://www.nist.gov/publications/us-election-expert-perspectives-end-end-verifiable-voting-systems

**Research limitation:** the INEC guidelines page lists the 2026 statutory handbook and operational PDFs, but the PDF files were not all independently retrieved and line-reviewed during this pass. The detailed operational implementation must be checked against the actual current PDF text before a production workflow is marked compliant.


## 9. Detailed review of the 2026 INEC operational guidelines

The 2026 Regulations and Guidelines for the Conduct of Elections were issued on 30 April 2026. A consolidated November 2026 edition published by PLAC reproduces the Act and the INEC guidelines; the official INEC site also publishes its 2026 political-party regulations. The following requirements were added after reviewing the consolidated operational clauses and should be converted into versioned workflow rules only after checking the official source PDF for the election in scope.

### 9.1 Accreditation and polling-unit attendance
- The Act s.47 and Guidelines clauses 15–16 require in-person voting at the polling unit where the voter is registered or assigned, with PVC/downloadable copy and BVAS authentication or another Commission-determined method.
- Guidelines clause 20 makes BVAS use mandatory in the prescribed procedure; clause 21 defines accreditation/voting steps; clause 22 describes failed accreditation and the route to notify the Commission through the REC.
- Clause 23 allows multiple BVAS devices in a polling unit above the Commission's threshold, but there remains one Presiding Officer and one Form EC8A result sheet for that polling unit. ONEC must therefore model device-level accreditation events separately from the polling-unit-level result record; it must not create one result per device.
- Clause 27 and Act s.54 address assistance for voters with disabilities. ONEC must include accessible public information, accessible reporting interfaces, assistive-technology compatibility and a way to record accessibility issues without disclosing unnecessary disability details.

### 9.2 Opening, materials and people allowed at the polling unit
- Guidelines clause 19 includes introduction of the Presiding Officer, inspection and recording of sensitive-material quantities/serial numbers, checking the ballot box and zero BVAS accreditation count, explaining the process, priority queues and opening procedures.
- Clause 17 lists the categories of people allowed at the polling unit. The app must represent INEC accreditation/appointment as an external credential and must never imply that a ONEC account grants a person access to a polling unit.
- The separate INEC Regulations and Guidelines for Political Parties 2026 clauses 18–19 distinguish polling-unit agents, ward collation agents and agents at other collation levels. Agent assignments must be scoped to the exact level and location, with an uploaded appointment reference and an INEC-accreditation status field. ONEC must not issue the INEC identity card or accredit an agent.

### 9.3 Counting, result-form and evidence chain
- Guidelines clause 39 covers cancellation of unused ballots, sorting and counting in the presence of eligible observers/agents, treatment of rejected ballots, one recount on demand, entry of scores in figures and words, totals cross-check, signature/date/stamp, announcement, countersignature request and duplicate copies.
- Clause 40 requires BVAS transmission of validated results and the scanned EC8A series to IReV. If upload fails, the Presiding Officer is to notify those present, notify designated supervisors/technical support, report the communication failure, and deliver BVAS plus original EC8A to the RA/Ward Collation Officer with the specified accompaniment. The guidelines then describe confirmation of transmission failure at the collation centre.
- Clause 41 requires the EC60(E) result poster to be completed and conspicuously pasted. ONEC's evidence checklist should therefore include a separate EC60(E) observation field, without making its absence an automatic legal determination by ONEC.
- Clause 42 addresses custody of original EC8A series and the Commission's first duplicate copy. ONEC should track custody references and hand-off evidence only where an authorised participant lawfully provides it; the platform must not claim official custody.
- Clause 43 and clauses 44–45 address over-voting, ballot/vote discrepancies and reporting/reconciliation. ONEC may calculate and flag discrepancies for human review, but must not independently cancel a result or apply legal consequences.

### 9.4 Collation rules and escalation
- Guidelines clauses 47–49 define designated collation locations and levels; clause 50 requires reconciliation of accredited-voter totals with BVAS and party scores with the directly transmitted result. It sets out fallback sources where the immediate lower-level INEC hardcopy is unavailable and provides a cancellation path where none of the specified source records are available.
- Clauses 52–56 establish the primacy of polling-unit forms/EC60E as building blocks, use of INEC copies where available, regeneration from lower-level records, and a process for resolving discrepancies.
- ONEC should model this as a **read-only evidence and reconciliation workflow**: capture the source type, exact form/reference, source level, timestamp, reviewer, comparison outcome, discrepancy, referral and final official publication link. It must not substitute its own hierarchy or calculations for the Commission's collation process.
- The prohibition on telephone calls during collation in clause 51 is a procedural rule for the designated officers. ONEC should not introduce chat, calls or notifications that encourage those officers to breach the rule; the platform should defer to the Commission's official instructions and the approved communication protocol.

### 9.5 Public and party-facing features to mirror (without impersonating INEC)
The INEC public portal exposes voter education and rights/responsibilities, voter registration and verification services, polling-unit identification, official results, political-party and candidate lists, election updates, state/LGA office information, the Electoral Operations Support Centre, Electoral Risk Management and Registration Area Centre references. ONEC should provide a curated directory of these services, source timestamps, change alerts and contextual guides, while opening the official INEC destination for statutory transactions.

The ONEC public directory and partner workspaces should be built around:
- Election calendar and authoritative notice links.
- Polling-unit and jurisdiction directory with source/version metadata.
- Candidate and party directory sourced from official publications and court-order updates.
- Observer/party-agent deployment by authorised role and location.
- Election-day checklist and materials inspection record.
- Accessibility and voter assistance information.
- Result-form evidence intake, EC60(E) poster observation and duplicate-copy references.
- Upload/transmission exception tracking and formal escalation records.
- Collation discrepancy review and source comparison.
- Incident, petition and post-election document-request tracking.

## 10. Additional primary references reviewed
- INEC, Regulations and Guidelines for the Conduct of Elections (2026) landing page: https://inecnigeria.org/elections/guidelines
- INEC, Regulations and Guidelines for Political Parties (2026), including clauses 18–19 on agent roles and accreditation: https://inecnigeria.org/documents/parties/Regulations-and-Guidelines-2026_UPDATED.pdf
- PLAC, Electoral Act 2026 including INEC Regulations and Guidelines for the Conduct of Elections (2026), first print November 2026. This is a secondary publisher's reproduction of the official texts: https://placng.org/i/wp-content/uploads/2026/12/Electoral-Act-2026-Including-INEC-Regulations-and-Guidelines-for-the-Conduct-of-Elections-2026.pdf
- INEC, public services and election information portal: https://www.inecnigeria.org/
- INEC Chairman's speech on result management validation safeguards (25 February 2026): https://wp1.inecnigeria.org/speech-by-the-chairman-independent-national-electoral-commission-inec-prof-joash-o-amupitan-san-at-the-meeting-with-resident-electoral-commissioners-recs-wednesday-25th-february-2026-and-sw/

**Important version-control rule:** election procedures can be amended or supplemented. Every ONEC election workspace must pin the actual applicable INEC guideline/manual version and effective date. Do not reuse the 2026 procedure automatically for another jurisdiction or a later Nigerian election without a legal and operational change review.
