# Nigeria legal and institutional baseline

**Review date:** 5 December 2026  
**Scope:** Product engineering reference only; not a legal opinion.

## Primary sources to verify before every election cycle

1. **Electoral Act 2026** — National Assembly official document: https://nass.gov.ng/documents/download/11248
2. **INEC Regulations and Guidelines for the Conduct of Elections (2026)** — INEC official publication page: https://inecnigeria.org/elections/guidelines
3. **INEC official portal** — https://www.inecnigeria.org/
4. **INEC official voter information** — https://www.inecnigeria.org/voters/education

The Electoral Act 2026 was assented to on 18 February 2026 and published in the Federal Republic of Nigeria Official Gazette on 2 March 2026. It repeals and replaces the Electoral Act 2022. Confirm the current consolidated text, commencement provisions, subsequent amendments, judicial decisions and current INEC directives with qualified Nigerian election counsel before deployment.

## Product boundary

This product is an independent civic information, evidence management and operational coordination platform. It is not commissioned by, affiliated with, or endorsed by INEC unless a formal agreement says otherwise. It must not:

- register voters or collect biometric voter data;
- issue or replace PVCs;
- accredit voters or cast ballots;
- control BVAS, IReV or INEC systems;
- collate or declare statutory election results;
- impersonate INEC, election officials, accredited observers or political parties;
- publish an unofficial observation as an official result.

## Evidence and result terminology

Every record must carry its provenance, submitting actor, timestamp, jurisdiction and review status. Use distinct labels:

- **Submitted observation:** received by this platform; not yet reviewed.
- **Reviewed observation:** checked under this platform's documented review process; still not an official declaration.
- **Disputed observation:** a material conflict or challenge is recorded.
- **Matched to official source:** cross-checked against a cited INEC publication or official result form source.
- **Official result:** only a result published or declared by the legally authorised INEC official/process, with a direct source reference.

Do not calculate a winner or imply statutory finality from crowd submissions or platform observations.

## Observer and party-agent workflow

INEC accreditation and applicable rules govern who may access polling units and collation centres and what observers and party agents may do. The platform may help record reports and documentary references, but must not issue accreditation or instruct participants to interfere with the process. Always verify the current INEC guideline clauses for the relevant election.

## Data protection and security review

Before collecting any personal information, complete a Nigeria Data Protection Act 2023 assessment and define lawful basis, purpose limitation, minimisation, retention, data-subject rights, processor contracts, incident response and cross-border transfer controls. Avoid collecting voter-register extracts, biometrics, identity documents or sensitive complainant details unless a documented lawful basis and approved secure process exist.

Required before operational launch:
- independent legal review of the current Electoral Act and INEC regulations;
- privacy impact assessment and security threat model;
- independent penetration test and remediation evidence;
- MFA for privileged users and strong account recovery;
- least-privilege access with two-person approval for sensitive actions;
- private evidence storage, malware scanning, encryption and retention schedule;
- immutable or externally anchored audit evidence;
- tested backups, disaster recovery and incident response;
- accessibility and low-bandwidth testing across Nigeria.

## Source maintenance

Store a source title, official URL, publication/effective date, retrieval timestamp, document hash and reviewer for every legal or operational rule encoded in the product. A new INEC guideline or court decision must trigger a documented review; do not silently change a legal rule in code.