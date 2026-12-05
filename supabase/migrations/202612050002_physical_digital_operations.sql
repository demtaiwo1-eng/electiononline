-- ONEC physical-to-digital election operations layer.
-- PRE-DEPLOYMENT MIGRATION: review with the dedicated ONEC Supabase project,
-- test RLS in staging, and obtain legal/security approval before applying.
begin;

create table if not exists public.field_activity_reports (
  id uuid primary key default gen_random_uuid(),
  election_id uuid references public.elections(id) on delete restrict,
  jurisdiction_id uuid not null references public.jurisdictions(id) on delete restrict,
  polling_unit_id uuid references public.polling_units(id) on delete restrict,
  report_type text not null check (report_type in ('opening_readiness','personnel','accessibility','materials','device_fault','connectivity','safety','procedure','other')),
  severity text not null default 'unassessed' check (severity in ('unassessed','low','medium','high','critical')),
  observed_at timestamptz not null,
  received_at timestamptz not null default now(),
  reporter_id uuid not null references auth.users(id),
  factual_description text not null check (length(factual_description) between 5 and 4000),
  evidence_record_id uuid references public.evidence_records(id) on delete restrict,
  source_device_id text,
  client_event_id uuid,
  review_status text not null default 'submitted' check (review_status in ('submitted','triaged','referred','verified','disputed','resolved','closed')),
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  review_note text,
  created_at timestamptz not null default now(),
  unique(reporter_id, client_event_id)
);

create table if not exists public.personnel_assignments (
  id uuid primary key default gen_random_uuid(),
  election_id uuid references public.elections(id) on delete restrict,
  jurisdiction_id uuid not null references public.jurisdictions(id) on delete restrict,
  polling_unit_id uuid references public.polling_units(id) on delete restrict,
  assignment_code text not null,
  role_title text not null,
  assigned_user_id uuid references auth.users(id),
  assignment_status text not null default 'planned' check (assignment_status in ('planned','confirmed','checked_in','delayed','absent','reassigned','completed','cancelled')),
  check_in_at timestamptz,
  checked_in_by uuid references auth.users(id),
  approved_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  unique(election_id, assignment_code)
);

create table if not exists public.logistics_movements (
  id uuid primary key default gen_random_uuid(),
  election_id uuid references public.elections(id) on delete restrict,
  jurisdiction_id uuid not null references public.jurisdictions(id) on delete restrict,
  manifest_reference text not null,
  movement_type text not null check (movement_type in ('request','dispatch','transit_update','receipt','shortage','damage','return','exception')),
  origin_label text,
  destination_label text,
  custodian_user_id uuid references auth.users(id),
  confirmed_by uuid references auth.users(id),
  item_summary jsonb not null default '{}'::jsonb,
  occurred_at timestamptz not null,
  recorded_by uuid not null references auth.users(id),
  evidence_record_id uuid references public.evidence_records(id) on delete restrict,
  created_at timestamptz not null default now()
);

create table if not exists public.connectivity_events (
  id uuid primary key default gen_random_uuid(),
  election_id uuid references public.elections(id) on delete restrict,
  jurisdiction_id uuid not null references public.jurisdictions(id) on delete restrict,
  polling_unit_id uuid references public.polling_units(id) on delete restrict,
  provider_label text,
  network_condition text not null check (network_condition in ('no_service','intermittent','slow','restored','power_outage','sync_failure','other')),
  observed_at timestamptz not null,
  reported_by uuid not null references auth.users(id),
  resolution_note text,
  restored_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.readiness_checks (
  id uuid primary key default gen_random_uuid(),
  election_id uuid references public.elections(id) on delete restrict,
  jurisdiction_id uuid not null references public.jurisdictions(id) on delete restrict,
  polling_unit_id uuid references public.polling_units(id) on delete restrict,
  check_code text not null,
  outcome text not null check (outcome in ('pass','fail','not_applicable','not_checked')),
  checked_by uuid not null references auth.users(id),
  checked_at timestamptz not null,
  evidence_record_id uuid references public.evidence_records(id) on delete restrict,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.operational_tasks (
  id uuid primary key default gen_random_uuid(),
  election_id uuid references public.elections(id) on delete restrict,
  jurisdiction_id uuid not null references public.jurisdictions(id) on delete restrict,
  task_type text not null check (task_type in ('technical_support','personnel_replacement','materials_followup','connectivity_support','safety_referral','data_correction','other')),
  title text not null,
  description text,
  priority text not null default 'normal' check (priority in ('low','normal','high','urgent')),
  task_status text not null default 'open' check (task_status in ('open','assigned','in_progress','blocked','resolved','cancelled')),
  assigned_to uuid references auth.users(id),
  created_by uuid not null references auth.users(id),
  due_at timestamptz,
  resolved_at timestamptz,
  resolution_summary text,
  created_at timestamptz not null default now()
);

create table if not exists public.official_notices (
  id uuid primary key default gen_random_uuid(),
  jurisdiction_id uuid references public.jurisdictions(id) on delete restrict,
  election_id uuid references public.elections(id) on delete restrict,
  title text not null,
  body text not null,
  official_source_url text not null,
  source_published_at timestamptz,
  approved_by uuid not null references auth.users(id),
  approved_at timestamptz not null,
  published_at timestamptz,
  expires_at timestamptz,
  correction_of uuid references public.official_notices(id) on delete restrict,
  status text not null default 'draft' check (status in ('draft','approved','published','expired','withdrawn')),
  created_at timestamptz not null default now()
);

create index if not exists idx_field_reports_jurisdiction_status on public.field_activity_reports(jurisdiction_id,review_status,received_at desc);
create index if not exists idx_field_reports_election_time on public.field_activity_reports(election_id,observed_at desc);
create index if not exists idx_personnel_jurisdiction_status on public.personnel_assignments(jurisdiction_id,assignment_status);
create index if not exists idx_logistics_manifest_time on public.logistics_movements(manifest_reference,occurred_at);
create index if not exists idx_connectivity_jurisdiction_time on public.connectivity_events(jurisdiction_id,observed_at desc);
create index if not exists idx_readiness_jurisdiction_check on public.readiness_checks(jurisdiction_id,check_code,checked_at desc);
create index if not exists idx_tasks_jurisdiction_status on public.operational_tasks(jurisdiction_id,task_status,priority);
create index if not exists idx_notices_publication on public.official_notices(status,published_at desc);

alter table public.field_activity_reports enable row level security;
alter table public.personnel_assignments enable row level security;
alter table public.logistics_movements enable row level security;
alter table public.connectivity_events enable row level security;
alter table public.readiness_checks enable row level security;
alter table public.operational_tasks enable row level security;
alter table public.official_notices enable row level security;

create policy "field reporters and scoped reviewers read field reports"
on public.field_activity_reports for select to authenticated
using (reporter_id = auth.uid() or public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','auditor','legal_reviewer']));
create policy "approved field roles submit field reports"
on public.field_activity_reports for insert to authenticated
with check (reporter_id = auth.uid() and public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','observer','party_agent','logistics_officer']));
create policy "scoped supervisors review field reports"
on public.field_activity_reports for update to authenticated
using (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','auditor','legal_reviewer']))
with check (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','auditor','legal_reviewer']));

create policy "scoped managers read personnel assignments"
on public.personnel_assignments for select to authenticated
using (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','auditor']));
create policy "scoped managers manage personnel assignments"
on public.personnel_assignments for all to authenticated
using (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin']))
with check (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin']));

create policy "scoped logistics roles read movements"
on public.logistics_movements for select to authenticated
using (recorded_by=auth.uid() or public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','logistics_officer','auditor']));
create policy "scoped logistics roles submit movements"
on public.logistics_movements for insert to authenticated
with check (recorded_by=auth.uid() and public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','logistics_officer']));

create policy "scoped users read connectivity events"
on public.connectivity_events for select to authenticated
using (reported_by=auth.uid() or public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','auditor']));
create policy "field roles submit connectivity events"
on public.connectivity_events for insert to authenticated
with check (reported_by=auth.uid() and public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','observer','logistics_officer']));

create policy "scoped users read readiness checks"
on public.readiness_checks for select to authenticated
using (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','auditor']));
create policy "field roles submit readiness checks"
on public.readiness_checks for insert to authenticated
with check (checked_by=auth.uid() and public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer']));

create policy "scoped users read operational tasks"
on public.operational_tasks for select to authenticated
using (created_by=auth.uid() or assigned_to=auth.uid() or public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','auditor']));
create policy "scoped supervisors manage operational tasks"
on public.operational_tasks for all to authenticated
using (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer']))
with check (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer']));

create policy "published official notices are public"
on public.official_notices for select to anon,authenticated
using (status='published' and (expires_at is null or expires_at>now()));
create policy "national and state admins manage notices"
on public.official_notices for all to authenticated
using (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin']))
with check (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin']));

-- Audit history remains server-written only. Do not grant clients UPDATE/DELETE.
commit;
