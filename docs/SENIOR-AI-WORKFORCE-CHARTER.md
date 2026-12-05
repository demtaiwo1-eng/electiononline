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
- 19 repositories were enumerated across the two GitHub accounts currently connected in ChatGPT.
- Repository onboarding tickets have been opened in each repository. These are queued work items, not proof that an agent has executed them.
- The ONEC dashboard contains an initial cross-project workforce preview. It is not a private, authenticated control plane.
- No autonomous GitHub coding runtime is currently connected. AppDeploy deployment access for the connected account is expired, and the intended dedicated Supabase account is not connected. Therefore persistent workforce data, authenticated management, secure GitHub token binding and actual background agent execution are not yet active.
- Do not reuse ONEC's election database for unrelated projects. The workforce needs its own isolated control-plane database and access policies.
- Until the runtime is connected, use GitHub Issues as the durable assignment register and do not represent role profiles as executing agents.

## Initial project inventory
See `AI-WORKFORCE-PROJECT-REGISTER.json`. Inventory is based on repositories visible to the two connected GitHub accounts; other accounts or unlisted repositories can be added after access is explicitly connected.
