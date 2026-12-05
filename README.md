# National Digital Elections System

Nigeria-wide civic election information, operations coordination and accountability platform. Designed for all 36 states and the Federal Capital Territory, with a national-to-polling-unit administrative hierarchy.

## Repositories
- Public dashboard: https://demtaiwo1-eng.github.io/electiononline.github.io/
- Application and database: https://github.com/demtaiwo1-eng/electiononline

## Platform boundary
This is independent civic technology. It is **not an INEC system** and does not replace INEC's statutory authority, BVAS, IReV, official collation or declarations. It must not conduct unofficial remote voting or present unofficial observations as official results.

## Planned portals
National command, state administration, election cycles, voter education and official links, party/candidate directory, polling operations, observer reporting, evidence-backed result monitoring, logistics, incidents, petitions, legal review, audit and public transparency.

## Legal baseline
As at December 2026, implementation must be reviewed against the Electoral Act 2026 and current INEC Regulations and Guidelines for the Conduct of Elections. The Electoral Act 2022 is no longer the current statutory baseline.
- INEC: https://inecnigeria.org/
- INEC Regulations and Guidelines: https://inecnigeria.org/elections/guidelines
- Electoral Act 2026 (National Assembly): https://nass.gov.ng/documents/download/11248

## Data integrity and safety
1. Every statistic needs an attributable source, retrieval timestamp and verification state.
2. No synthetic voter counts, polling-unit totals, observer coverage or election results in production.
3. Distinguish submitted, reviewed, disputed, matched-to-official-source and officially published information.
4. Preserve evidence provenance and append-only audit history.
5. Enforce least privilege, separation of duties and independent review.
6. Never expose personal voter data, protected complainant information or sensitive security details.

## Current status
- [x] National dashboard foundation and 37-jurisdiction selector.
- [x] Core PostgreSQL schema for jurisdictions, cycles, elections, parties, candidates, polling units, evidence, observations, incidents and audit events.
- [x] Initial role-based row-level security policies.
- [ ] Production database project, authentication and MFA.
- [ ] Official INEC geography and polling-unit ingestion with source provenance.
- [ ] Secure evidence storage, malware scanning and retention controls.
- [ ] API services, automated tests, threat model and independent security review.
- [ ] Operational integrations and legal/compliance sign-off.

## Database setup
Review and apply `supabase/migrations/` to a new PostgreSQL/Supabase project. Configure Auth and private Storage buckets separately. Never commit service-role keys, database passwords, voter registers or private evidence.

The initial migration seeds Nigeria, its 36 states, the FCT and elective-office types only. It does not invent polling-unit or voter totals.