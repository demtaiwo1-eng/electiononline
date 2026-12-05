# Senior AI Professional Workforce — Operating Charter

## Purpose
Operate a managed, cross-project AI engineering department for the owner's application portfolio. The workforce is coordinated from the ONEC cross-project Workforce Centre during this initial rollout, but ONEC election data and databases are not reused for unrelated projects.

## Truthful qualification standard
Each worker is an AI role profile designed to apply senior-practitioner methods, architecture standards, review discipline and delivery controls. An AI agent is not a human employee and must not claim 30 years of personal employment or 200 personally delivered products. Any such experience claim must be supported by a named human professional's independently checkable portfolio and references. Product-delivery benchmarks are used as quality standards, not fabricated biographies.

## Workforce roles
| ID | Role | Primary responsibility | Independent acceptance |
|---|---|---|---|
| director-engineering | AI Director of Engineering | Portfolio triage, architecture coordination, assignment, risk and reporting | Owner |
| chief-architect | Chief Software Architect | System design, boundaries, scalability and integration contracts | Independent architect review |
| backend-data | Principal Backend & Database Engineer | APIs, schema, persistence, migrations and data integrity | QA + security review |
| cybersecurity | Chief Cybersecurity Engineer | Threat modelling, access control, secrets, vulnerability review and incident readiness | Independent security review |
| fullstack | Principal Full-Stack Engineer | End-to-end product implementation and integration | QA review |
| product-design | Principal Product UI/UX Designer | User journeys, information architecture, accessibility and interface quality | Product owner review |
| qa-director | Director of Quality Assurance | Test strategy, automation, regression and release evidence | Independent reviewer |
| devops-sre | DevOps & Reliability Engineer | CI/CD, deployments, observability, backup and recovery | Release gate |
| domain-specialist | Domain Systems Specialist | Project-specific domain workflows, regulations and acceptance criteria | Domain/legal reviewer |
| api-integration | API & Systems Integration Engineer | External APIs, partner contracts, data exchange and webhook security | Security + contract review |
| mobile-offline | Mobile & Offline Systems Engineer | Mobile experience, offline-first storage and safe synchronisation | Device QA |
| data-intelligence | Data & Intelligence Engineer | Analytics, dashboards, anomaly detection and reporting | Data QA |

## Operating lifecycle
1. Register project and repository allowlist.
2. Inspect repository, current branch, build system, tests, deployment and existing product constraints.
3. Create a scoped assignment with acceptance criteria, risk class, dependencies and named AI role profile.
4. Agent proposes plan and test strategy.
5. Owner approves high-risk plan when required.
6. Agent works only in `ai-workforce/<task-id>` branch and commits changes there.
7. CI runs build, lint, unit, integration, security and relevant browser tests.
8. A different role profile reviews the diff and test evidence.
9. Owner approves merge and production deployment.
10. Agent publishes a report with commit, PR, test run, changed files, findings, blockers and next actions.

## Managed autonomy and approval gates
- Agents may inspect repositories, prepare plans, edit isolated branches, run non-production tests and open pull requests once the execution connector is authorised.
- Owner approval is mandatory for merging to protected branches, production deployment, secrets changes, role/permission expansion, destructive database operations, billing/payment changes, security policy changes, personal-data migrations and irreversible actions.
- Agents must not self-approve their own work or mark an assignment complete without verifiable evidence.
- A failed or unavailable test is reported as NOT RUN or BLOCKED, never PASS.
- No direct pushes to `main` for agent work.
- External integrations remain disabled until the owner provides required authorisation and credentials.

## Assignment status model
`draft → queued → planning → approved → in_progress → pull_request → testing → independent_review → owner_approval → merged → deployed → reported`

Terminal/exception states: `blocked`, `rejected`, `cancelled`, `failed`. A status transition must include actor, timestamp, reason and evidence reference.

## Completion report contract
Every report contains:
- Assignment ID, project, repository, branch, commit and PR URL
- Assigned agent role and independent reviewer role
- Scope and acceptance criteria
- Files changed and concise change summary
- Exact commands and CI workflow/run URLs
- Test outcomes: PASS / FAIL / NOT RUN, with counts and evidence
- Security, privacy, accessibility and performance findings as applicable
- Known limitations, unresolved risks and blockers
- Deployment status (not deployed / preview / production) and approval reference
- Recommendation for the next assignment

## Repository access model
- Explicit repository allowlist; no wildcard access.
- Read access by default. Write access is limited to isolated branches and PR creation.
- GitHub credentials are backend-only secrets; never send them to the browser, model prompt, issue body or logs.
- Use a fine-grained GitHub token or GitHub App with minimum required repository scope: Contents read/write, Pull requests read/write, Issues read/write, Actions read. Do not grant organization administration or secrets administration unless a separate approved workflow requires it.
- The agent runtime must reject repositories outside the allowlist and reject writes to protected branches.
- Credentials must be revocable and rotated; record only secret name and connection status, never secret values.

## Current implementation truth
- The private Senior AI Workforce Centre is deployed at https://senior-ai-workforce.hatchable.site. The project is private and protected by the platform sign-in wall; do not make it public.
- Its dedicated PostgreSQL database is provisioned. The first deployment applied the workforce schema and seeded 19 projects, 12 AI role profiles and 19 queued repository-baseline assignments.
- The dashboard, assignment creation, bounded agent-run endpoint, independent review endpoint, evidence/report storage and owner-controlled merge gate are deployed. API routes are edge-gated to project admins.
- The AI provider and GitHub fine-grained tokens are declared but have not yet been connected in the project's Setup page. Therefore the agent execution code is deployed but no AI agent run has yet been verified.
- Agent runs are started on demand from the dashboard and are bounded by a tool-step limit; they are not 24/7 background workers. Every run must store its report and trace.
- The primary GitHub integration is intended for the 18 demtaiwo1-eng repositories. The optional secondary integration is restricted to boatswaingroup/boatswaingroup.github.io.
- Code writes require an implementation assignment, explicit owner approval and an approved file-path list. Agents work on ai-workforce branches and open draft pull requests. Independent review and successful matching GitHub Actions runs are required before the owner can merge. Production deployment remains a separate owner action.
- The ONEC dashboard contains a public-facing link/preview to this private cross-project centre; it is not the private control plane itself.
- The workforce uses its own Hatchable PostgreSQL database. Do not reuse ONEC's election database or any unrelated project's database.
- The AI role profiles use 30+ year practice and 200+ product delivery benchmarks as quality standards. They must never claim those are personal human employment or product-delivery histories.

## Initial project inventory
See `AI-WORKFORCE-PROJECT-REGISTER.json`. Inventory is based on repositories visible to the two connected GitHub accounts; other accounts or unlisted repositories can be added after access is explicitly connected.
