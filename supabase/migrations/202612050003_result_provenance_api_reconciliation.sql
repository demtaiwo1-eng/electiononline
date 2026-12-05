-- ONEC result provenance, API ingestion and reconciliation foundation.
-- Apply only in the dedicated ONEC Supabase project after staging/RLS review.
-- This migration DOES NOT connect to INEC or confer authority to collate/declarereturn.
begin;

create table if not exists public.integration_sources (
  id uuid primary key default gen_random_uuid(),
  source_code text not null unique,
  display_name text not null,
  owner_organisation text not null,
  integration_status text not null default 'not_authorised'
    check (integration_status in ('not_authorised','application_pending','authorised_sandbox','authorised_production','suspended','revoked')),
  authority_reference text,
  approved_scope jsonb not null default '{}'::jsonb,
  approved_by uuid references auth.users(id),
  approved_at timestamptz,
  credential_reference text,
  last_success_at timestamptz,
  created_at timestamptz not null default now(),
  check (integration_status not in ('authorised_sandbox','authorised_production') or
         (authority_reference is not null and approved_by is not null and approved_at is not null))
);

create table if not exists public.integration_receipts (
  id uuid primary key default gen_random_uuid(),
  source_id uuid not null references public.integration_sources(id) on delete restrict,
  external_event_id text,
  received_at timestamptz not null default now(),
  source_created_at timestamptz,
  source_signature_valid boolean,
  transport_identity text,
  payload_sha256 text not null check (payload_sha256 ~ '^[a-f0-9]{64}$'),
  payload_schema_version text not null,
  idempotency_key text not null,
  payload_metadata jsonb not null default '{}'::jsonb,
  ingest_status text not null default 'received'
    check (ingest_status in ('received','signature_failed','schema_failed','duplicate','quarantined','validated','rejected')),
  rejection_reason text,
  unique(source_id,idempotency_key)
);

create table if not exists public.result_submissions (
  id uuid primary key default gen_random_uuid(),
  election_id uuid not null references public.elections(id) on delete restrict,
  jurisdiction_id uuid not null references public.jurisdictions(id) on delete restrict,
  polling_unit_id uuid references public.polling_units(id) on delete restrict,
  source_id uuid references public.integration_sources(id) on delete restrict,
  receipt_id uuid references public.integration_receipts(id) on delete restrict,
  record_kind text not null check (record_kind in ('physical_ec8a','inec_irev_copy','official_certified_record','observer_report','party_agent_copy','manual_transcription','other')),
  source_reference text,
  source_observed_at timestamptz,
  received_at timestamptz not null default now(),
  document_sha256 text check (document_sha256 is null or document_sha256 ~ '^[a-f0-9]{64}$'),
  evidence_record_id uuid references public.evidence_records(id) on delete restrict,
  accreditation_total integer check (accreditation_total is null or accreditation_total >= 0),
  registered_voters integer check (registered_voters is null or registered_voters >= 0),
  votes_cast integer check (votes_cast is null or votes_cast >= 0),
  valid_votes integer check (valid_votes is null or valid_votes >= 0),
  rejected_votes integer check (rejected_votes is null or rejected_votes >= 0),
  cancelled_votes integer check (cancelled_votes is null or cancelled_votes >= 0),
  candidate_totals jsonb not null default '{}'::jsonb,
  validation_status text not null default 'pending'
    check (validation_status in ('pending','passed','flagged','rejected','superseded')),
  trust_status text not null default 'unverified'
    check (trust_status in ('unverified','source_authenticated','human_reviewed','officially_confirmed','disputed')),
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  check (valid_votes is null or rejected_votes is null or votes_cast is null or valid_votes + rejected_votes <= votes_cast),
  check (votes_cast is null or accreditation_total is null or votes_cast <= accreditation_total),
  check (accreditation_total is null or registered_voters is null or accreditation_total <= registered_voters)
);

create table if not exists public.result_validation_findings (
  id uuid primary key default gen_random_uuid(),
  submission_id uuid not null references public.result_submissions(id) on delete restrict,
  rule_code text not null,
  severity text not null check (severity in ('info','warning','critical')),
  finding text not null,
  observed_value jsonb,
  expected_value jsonb,
  disposition text not null default 'open'
    check (disposition in ('open','accepted_with_reason','corrected_by_new_submission','dismissed_after_review')),
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  review_reason text,
  created_at timestamptz not null default now()
);

create table if not exists public.result_reconciliation_events (
  id uuid primary key default gen_random_uuid(),
  election_id uuid not null references public.elections(id) on delete restrict,
  jurisdiction_id uuid not null references public.jurisdictions(id) on delete restrict,
  polling_unit_id uuid references public.polling_units(id) on delete restrict,
  event_type text not null check (event_type in ('source_received','hash_verified','signature_verified','arithmetic_checked','cross_source_match','mismatch_detected','human_review','source_superseded','reconciliation_approved','reconciliation_reopened')),
  submission_ids uuid[] not null default '{}',
  event_detail jsonb not null default '{}'::jsonb,
  actor_id uuid references auth.users(id),
  occurred_at timestamptz not null default now()
);

create table if not exists public.collation_snapshots (
  id uuid primary key default gen_random_uuid(),
  election_id uuid not null references public.elections(id) on delete restrict,
  jurisdiction_id uuid not null references public.jurisdictions(id) on delete restrict,
  collation_level text not null check (collation_level in ('polling_unit','ward','lga','state','national')),
  scope_reference text not null,
  included_submission_ids uuid[] not null default '{}',
  totals jsonb not null default '{}'::jsonb,
  excluded_count integer not null default 0 check (excluded_count >= 0),
  unresolved_findings_count integer not null default 0 check (unresolved_findings_count >= 0),
  snapshot_sha256 text not null check (snapshot_sha256 ~ '^[a-f0-9]{64}$'),
  status text not null check (status in ('internal_provisional','reviewed_independent','official_source_reconciled','published_non_official')),
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create index if not exists idx_integration_receipts_source_time on public.integration_receipts(source_id,received_at desc);
create index if not exists idx_result_submissions_scope on public.result_submissions(election_id,jurisdiction_id,polling_unit_id,created_at desc);
create index if not exists idx_result_submissions_trust on public.result_submissions(election_id,validation_status,trust_status);
create index if not exists idx_result_findings_open on public.result_validation_findings(submission_id,disposition,severity);
create index if not exists idx_reconciliation_scope on public.result_reconciliation_events(election_id,jurisdiction_id,occurred_at desc);
create index if not exists idx_collation_scope on public.collation_snapshots(election_id,collation_level,jurisdiction_id,created_at desc);

alter table public.integration_sources enable row level security;
alter table public.integration_receipts enable row level security;
alter table public.result_submissions enable row level security;
alter table public.result_validation_findings enable row level security;
alter table public.result_reconciliation_events enable row level security;
alter table public.collation_snapshots enable row level security;

-- Integration credentials are never stored here; credential_reference points to a managed secret.
create policy "integration sources visible to authorised reviewers"
on public.integration_sources for select to authenticated
using (public.has_workspace_role((select id from public.jurisdictions order by id limit 1),
 array['national_admin','auditor','legal_reviewer']));
create policy "result submissions scoped read"
on public.result_submissions for select to authenticated
using (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','observer','party_agent','auditor','legal_reviewer']));
create policy "result findings scoped read"
on public.result_validation_findings for select to authenticated
using (exists(select 1 from public.result_submissions s where s.id=submission_id and
 public.has_workspace_role(s.jurisdiction_id,array['national_admin','state_admin','election_officer','auditor','legal_reviewer'])));
create policy "reconciliation events scoped read"
on public.result_reconciliation_events for select to authenticated
using (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','auditor','legal_reviewer']));
create policy "collation snapshots scoped read"
on public.collation_snapshots for select to authenticated
using (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','observer','party_agent','auditor','legal_reviewer']));

-- No client-side INSERT/UPDATE/DELETE policies on integration receipts, result submissions,
-- findings, reconciliation events or snapshots. A hardened Edge Function/service role
-- must verify signatures, hash payloads, run validation, and append records.
-- No update/delete policy is provided: original submissions and events are preserved.
commit;
