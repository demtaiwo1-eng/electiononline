-- National Digital Elections System
-- Baseline schema for PostgreSQL / Supabase. This is an independent civic
-- information and accountability platform, not an INEC voting or declaration system.
begin;

create extension if not exists pgcrypto;

create table if not exists public.jurisdictions (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  level text not null check (level in ('national','state','fct','senatorial_district','federal_constituency','state_constituency','lga','ward','polling_unit')),
  parent_id uuid references public.jurisdictions(id) on delete restrict,
  official_source_url text,
  source_checked_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  phone text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.workspace_memberships (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  jurisdiction_id uuid references public.jurisdictions(id) on delete cascade,
  role text not null check (role in ('national_admin','state_admin','election_officer','observer','party_agent','auditor','legal_reviewer','logistics_officer','public_information_officer')),
  status text not null default 'pending' check (status in ('pending','active','suspended','revoked')),
  approved_by uuid references auth.users(id),
  approved_at timestamptz,
  created_at timestamptz not null default now(),
  unique(user_id,jurisdiction_id,role)
);

create table if not exists public.election_cycles (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  cycle_type text not null check (cycle_type in ('general','off_cycle','bye_election','rerun','supplementary','area_council')),
  start_date date,
  end_date date,
  legal_basis text not null default 'Electoral Act 2026',
  status text not null default 'planning' check (status in ('planning','scheduled','active','completed','archived')),
  source_url text,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.elections (
  id uuid primary key default gen_random_uuid(),
  cycle_id uuid not null references public.election_cycles(id) on delete restrict,
  jurisdiction_id uuid not null references public.jurisdictions(id) on delete restrict,
  election_type text not null,
  election_date date,
  status text not null default 'planned' check (status in ('planned','scheduled','in_progress','concluded','cancelled')),
  official_reference_url text,
  created_at timestamptz not null default now(),
  unique(cycle_id,jurisdiction_id,election_type)
);

create table if not exists public.elective_offices (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  title text not null,
  tier text not null check (tier in ('federal','state','fct_area_council')),
  description text
);

create table if not exists public.political_parties (
  id uuid primary key default gen_random_uuid(),
  official_name text not null,
  acronym text not null,
  official_symbol_reference text,
  source_url text,
  verified_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.candidates (
  id uuid primary key default gen_random_uuid(),
  election_id uuid not null references public.elections(id) on delete restrict,
  office_id uuid not null references public.elective_offices(id) on delete restrict,
  party_id uuid references public.political_parties(id) on delete restrict,
  candidate_name text not null,
  nomination_reference text,
  source_url text,
  verification_status text not null default 'unverified' check (verification_status in ('unverified','pending_review','verified','disputed','withdrawn')),
  verified_by uuid references auth.users(id),
  verified_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.polling_units (
  id uuid primary key default gen_random_uuid(),
  jurisdiction_id uuid not null references public.jurisdictions(id) on delete restrict,
  official_code text not null unique,
  official_name text,
  address text,
  latitude double precision,
  longitude double precision,
  source_url text,
  source_checked_at timestamptz,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  check (latitude is null or latitude between -90 and 90),
  check (longitude is null or longitude between -180 and 180)
);

create table if not exists public.evidence_records (
  id uuid primary key default gen_random_uuid(),
  election_id uuid references public.elections(id) on delete restrict,
  jurisdiction_id uuid references public.jurisdictions(id) on delete restrict,
  polling_unit_id uuid references public.polling_units(id) on delete restrict,
  record_type text not null check (record_type in ('official_document','result_form_reference','observer_report','incident_attachment','logistics_receipt','training_record','other')),
  title text not null,
  description text,
  source_url text,
  storage_object_path text,
  sha256_hex text,
  submitted_by uuid not null references auth.users(id),
  submitted_at timestamptz not null default now(),
  review_status text not null default 'submitted' check (review_status in ('submitted','under_review','verified','rejected','disputed')),
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  review_note text,
  visibility text not null default 'restricted' check (visibility in ('restricted','public_summary')),
  created_at timestamptz not null default now()
);

create table if not exists public.result_observations (
  id uuid primary key default gen_random_uuid(),
  election_id uuid not null references public.elections(id) on delete restrict,
  polling_unit_id uuid not null references public.polling_units(id) on delete restrict,
  candidate_id uuid references public.candidates(id) on delete restrict,
  votes_observed integer check (votes_observed is null or votes_observed >= 0),
  accredited_voters_observed integer check (accredited_voters_observed is null or accredited_voters_observed >= 0),
  source_evidence_id uuid references public.evidence_records(id) on delete restrict,
  source_kind text not null check (source_kind in ('observer_transcription','party_agent_copy','official_publication_reference','other')),
  status text not null default 'submitted' check (status in ('submitted','reviewed','disputed','matched_to_official_source','superseded')),
  official_source_url text,
  submitted_by uuid not null references auth.users(id),
  submitted_at timestamptz not null default now(),
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  review_note text,
  disclaimer text not null default 'Unofficial observation; not an INEC result or declaration.'
);

create table if not exists public.incident_reports (
  id uuid primary key default gen_random_uuid(),
  election_id uuid references public.elections(id) on delete restrict,
  jurisdiction_id uuid references public.jurisdictions(id) on delete restrict,
  polling_unit_id uuid references public.polling_units(id) on delete restrict,
  category text not null,
  description text not null,
  occurred_at timestamptz,
  reported_by uuid not null references auth.users(id),
  status text not null default 'submitted' check (status in ('submitted','triaged','referred','resolved','closed','dismissed')),
  severity text not null default 'unassessed' check (severity in ('unassessed','low','medium','high','critical')),
  referral_reference text,
  created_at timestamptz not null default now()
);

create table if not exists public.audit_events (
  id bigint generated always as identity primary key,
  actor_user_id uuid references auth.users(id),
  action text not null,
  table_name text not null,
  record_id text,
  jurisdiction_id uuid references public.jurisdictions(id),
  before_data jsonb,
  after_data jsonb,
  request_id text,
  occurred_at timestamptz not null default now()
);

create index if not exists idx_jurisdictions_parent on public.jurisdictions(parent_id);
create index if not exists idx_memberships_user_status on public.workspace_memberships(user_id,status);
create index if not exists idx_elections_cycle_jurisdiction on public.elections(cycle_id,jurisdiction_id);
create index if not exists idx_evidence_election_status on public.evidence_records(election_id,review_status);
create index if not exists idx_observations_election_pu on public.result_observations(election_id,polling_unit_id);
create index if not exists idx_incidents_jurisdiction_status on public.incident_reports(jurisdiction_id,status);
create index if not exists idx_audit_occurred_at on public.audit_events(occurred_at desc);

-- Helper is intentionally read-only and checks active, approved membership.
create or replace function public.has_workspace_role(target_jurisdiction uuid, allowed_roles text[])
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.workspace_memberships m
    where m.user_id = auth.uid()
      and m.status = 'active'
      and m.role = any(allowed_roles)
      and (
        m.jurisdiction_id is null
        or target_jurisdiction is null
        or m.jurisdiction_id = target_jurisdiction
      )
  );
$$;

alter table public.jurisdictions enable row level security;
alter table public.profiles enable row level security;
alter table public.workspace_memberships enable row level security;
alter table public.election_cycles enable row level security;
alter table public.elections enable row level security;
alter table public.elective_offices enable row level security;
alter table public.political_parties enable row level security;
alter table public.candidates enable row level security;
alter table public.polling_units enable row level security;
alter table public.evidence_records enable row level security;
alter table public.result_observations enable row level security;
alter table public.incident_reports enable row level security;
alter table public.audit_events enable row level security;

-- Public reference data may be read; write access is reserved for approved admins.
create policy "read jurisdiction directory" on public.jurisdictions for select to anon, authenticated using (true);
create policy "national admins manage jurisdictions" on public.jurisdictions for all to authenticated using (public.has_workspace_role(null,array['national_admin'])) with check (public.has_workspace_role(null,array['national_admin']));
create policy "users read own profile" on public.profiles for select to authenticated using (id=auth.uid());
create policy "users update own profile" on public.profiles for update to authenticated using (id=auth.uid()) with check (id=auth.uid());
create policy "users read own memberships" on public.workspace_memberships for select to authenticated using (user_id=auth.uid() or public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin']));
create policy "national admins manage memberships" on public.workspace_memberships for all to authenticated using (public.has_workspace_role(null,array['national_admin'])) with check (public.has_workspace_role(null,array['national_admin']));
create policy "read election cycles" on public.election_cycles for select to anon, authenticated using (status <> 'archived');
create policy "national admins manage cycles" on public.election_cycles for all to authenticated using (public.has_workspace_role(null,array['national_admin'])) with check (public.has_workspace_role(null,array['national_admin']));
create policy "read elections" on public.elections for select to anon, authenticated using (true);
create policy "admins manage elections" on public.elections for all to authenticated using (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin'])) with check (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin']));
create policy "read office directory" on public.elective_offices for select to anon, authenticated using (true);
create policy "national admins manage offices" on public.elective_offices for all to authenticated using (public.has_workspace_role(null,array['national_admin'])) with check (public.has_workspace_role(null,array['national_admin']));
create policy "read party directory" on public.political_parties for select to anon, authenticated using (true);
create policy "national admins manage parties" on public.political_parties for all to authenticated using (public.has_workspace_role(null,array['national_admin'])) with check (public.has_workspace_role(null,array['national_admin']));
create policy "read candidate directory" on public.candidates for select to anon, authenticated using (verification_status='verified');
create policy "admins manage candidates" on public.candidates for all to authenticated
using (exists (select 1 from public.elections e where e.id=candidates.election_id and public.has_workspace_role(e.jurisdiction_id,array['national_admin','state_admin'])))
with check (exists (select 1 from public.elections e where e.id=candidates.election_id and public.has_workspace_role(e.jurisdiction_id,array['national_admin','state_admin'])));
create policy "read polling unit directory" on public.polling_units for select to anon, authenticated using (active=true);
create policy "admins manage polling units" on public.polling_units for all to authenticated using (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin'])) with check (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin']));
create policy "submitters and reviewers read evidence" on public.evidence_records for select to authenticated using (submitted_by=auth.uid() or public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','auditor','legal_reviewer']));
create policy "approved field roles submit evidence" on public.evidence_records for insert to authenticated with check (submitted_by=auth.uid() and public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','observer','party_agent','logistics_officer']));
create policy "reviewers update evidence" on public.evidence_records for update to authenticated using (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','auditor','legal_reviewer'])) with check (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','auditor','legal_reviewer']));
create policy "read reviewed result observations" on public.result_observations for select to anon, authenticated using (status in ('reviewed','matched_to_official_source'));
create policy "submit own result observations" on public.result_observations for insert to authenticated
with check (submitted_by=auth.uid() and exists (
  select 1 from public.polling_units pu
  where pu.id=result_observations.polling_unit_id
    and public.has_workspace_role(pu.jurisdiction_id,array['national_admin','state_admin','observer','party_agent'])
));
create policy "review result observations" on public.result_observations for update to authenticated
using (exists (select 1 from public.polling_units pu where pu.id=result_observations.polling_unit_id and public.has_workspace_role(pu.jurisdiction_id,array['national_admin','state_admin','auditor'])))
with check (exists (select 1 from public.polling_units pu where pu.id=result_observations.polling_unit_id and public.has_workspace_role(pu.jurisdiction_id,array['national_admin','state_admin','auditor'])));
create policy "reporters and reviewers read incidents" on public.incident_reports for select to authenticated using (reported_by=auth.uid() or public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','legal_reviewer']));
create policy "approved users submit incidents" on public.incident_reports for insert to authenticated with check (reported_by=auth.uid() and public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','election_officer','observer','party_agent']));
create policy "reviewers manage incidents" on public.incident_reports for update to authenticated using (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','legal_reviewer'])) with check (public.has_workspace_role(jurisdiction_id,array['national_admin','state_admin','legal_reviewer']));
create policy "auditors read audit events" on public.audit_events for select to authenticated using (public.has_workspace_role(jurisdiction_id,array['national_admin','auditor']));
-- Audit rows are written by trusted server-side functions/triggers only. No client INSERT/UPDATE/DELETE policy is granted.

-- Seed the national root and all 36 states plus FCT. No voter or polling-unit
-- totals are seeded; those require a sourced official INEC dataset.
insert into public.jurisdictions(code,name,level)
values ('NG','Nigeria','national')
on conflict (code) do nothing;

insert into public.jurisdictions(code,name,level,parent_id)
select s.code,s.name,s.level,n.id
from (values
('NG-AB','Abia','state'),('NG-AD','Adamawa','state'),('NG-AK','Akwa Ibom','state'),('NG-AN','Anambra','state'),
('NG-BA','Bauchi','state'),('NG-BY','Bayelsa','state'),('NG-BE','Benue','state'),('NG-BO','Borno','state'),
('NG-CR','Cross River','state'),('NG-DE','Delta','state'),('NG-EB','Ebonyi','state'),('NG-ED','Edo','state'),
('NG-EK','Ekiti','state'),('NG-EN','Enugu','state'),('NG-GO','Gombe','state'),('NG-IM','Imo','state'),
('NG-JI','Jigawa','state'),('NG-KD','Kaduna','state'),('NG-KN','Kano','state'),('NG-KT','Katsina','state'),
('NG-KE','Kebbi','state'),('NG-KO','Kogi','state'),('NG-KW','Kwara','state'),('NG-LA','Lagos','state'),
('NG-NA','Nasarawa','state'),('NG-NI','Niger','state'),('NG-OG','Ogun','state'),('NG-ON','Ondo','state'),
('NG-OS','Osun','state'),('NG-OY','Oyo','state'),('NG-PL','Plateau','state'),('NG-RI','Rivers','state'),
('NG-SO','Sokoto','state'),('NG-TA','Taraba','state'),('NG-YO','Yobe','state'),('NG-ZA','Zamfara','state'),
('NG-FC','Federal Capital Territory','fct')
) as s(code,name,level)
cross join public.jurisdictions n
where n.code='NG'
on conflict (code) do nothing;

insert into public.elective_offices(code,title,tier) values
('PRESIDENT','President of the Federal Republic','federal'),
('GOVERNOR','State Governor','state'),
('SENATE','Senator','federal'),
('HOUSE_REP','Member, House of Representatives','federal'),
('STATE_ASSEMBLY','Member, State House of Assembly','state'),
('FCT_CHAIRMAN','FCT Area Council Chairman','fct_area_council'),
('FCT_COUNCILLOR','FCT Area Council Councillor','fct_area_council')
on conflict (code) do nothing;

commit;