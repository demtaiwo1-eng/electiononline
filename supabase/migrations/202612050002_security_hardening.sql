-- ONEC security hardening: least privilege, immutable submissions, append-only audit.
-- Apply only to the dedicated ONEC Supabase project after the correct account is connected.
begin;

-- A global membership is reserved for national administrators. Scoped roles must
-- carry a jurisdiction. This prevents a state-level role from becoming global
-- when a policy checks a NULL target jurisdiction.
alter table public.workspace_memberships
  add constraint workspace_membership_role_scope_ck
  check (
    (role = 'national_admin' and jurisdiction_id is null)
    or
    (role <> 'national_admin' and jurisdiction_id is not null)
  ) not valid;

-- Tighten the SECURITY DEFINER helper: fixed search_path, fully qualified table,
-- explicit role scope. The function does not accept arbitrary dynamic SQL.
create or replace function public.has_workspace_role(target_jurisdiction uuid, allowed_roles text[])
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select exists (
    select 1
    from public.workspace_memberships as m
    where m.user_id = auth.uid()
      and m.status = 'active'
      and m.role = any(allowed_roles)
      and (
        (target_jurisdiction is null and m.role = 'national_admin' and m.jurisdiction_id is null)
        or
        (target_jurisdiction is not null and (
          (m.role = 'national_admin' and m.jurisdiction_id is null)
          or m.jurisdiction_id = target_jurisdiction
        ))
      )
  );
$$;

revoke all on function public.has_workspace_role(uuid,text[]) from public;
grant execute on function public.has_workspace_role(uuid,text[]) to authenticated;

-- Clients can update only the fields that are intended to be user-editable.
revoke update on public.profiles from authenticated;
grant update (display_name) on public.profiles to authenticated;

-- Evidence submitters cannot rewrite the original submission, source, storage
-- object, checksum, submitter or timestamps during review.
revoke update on public.evidence_records from authenticated;
grant update (review_status, review_note, visibility) on public.evidence_records to authenticated;

create or replace function public.guard_evidence_review_update()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog, public
as $$
begin
  if new.id is distinct from old.id
     or new.election_id is distinct from old.election_id
     or new.jurisdiction_id is distinct from old.jurisdiction_id
     or new.polling_unit_id is distinct from old.polling_unit_id
     or new.record_type is distinct from old.record_type
     or new.title is distinct from old.title
     or new.description is distinct from old.description
     or new.source_url is distinct from old.source_url
     or new.storage_object_path is distinct from old.storage_object_path
     or new.sha256_hex is distinct from old.sha256_hex
     or new.submitted_by is distinct from old.submitted_by
     or new.submitted_at is distinct from old.submitted_at
     or new.created_at is distinct from old.created_at
  then
    raise exception 'Original evidence submission fields are immutable';
  end if;

  if old.submitted_by = auth.uid() then
    raise exception 'Submitters cannot review their own evidence';
  end if;

  if new.review_status not in ('under_review','verified','rejected','disputed') then
    raise exception 'Invalid evidence review transition';
  end if;
  if new.visibility = 'public_summary' and new.review_status <> 'verified' then
    raise exception 'Only verified evidence may be published as a public summary';
  end if;

  new.reviewed_by := auth.uid();
  new.reviewed_at := now();
  return new;
end;
$$;

drop trigger if exists evidence_review_guard on public.evidence_records;
create trigger evidence_review_guard
before update on public.evidence_records
for each row execute function public.guard_evidence_review_update();

-- Result observations preserve the submitted figures and source identity.
-- Reviewers may change only review state/note; reviewer identity/time are server-set.
revoke update on public.result_observations from authenticated;
grant update (status, review_note) on public.result_observations to authenticated;

create or replace function public.guard_result_review_update()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog, public
as $$
begin
  if new.id is distinct from old.id
     or new.election_id is distinct from old.election_id
     or new.polling_unit_id is distinct from old.polling_unit_id
     or new.candidate_id is distinct from old.candidate_id
     or new.votes_observed is distinct from old.votes_observed
     or new.accredited_voters_observed is distinct from old.accredited_voters_observed
     or new.source_evidence_id is distinct from old.source_evidence_id
     or new.source_kind is distinct from old.source_kind
     or new.official_source_url is distinct from old.official_source_url
     or new.submitted_by is distinct from old.submitted_by
     or new.submitted_at is distinct from old.submitted_at
     or new.disclaimer is distinct from old.disclaimer
  then
    raise exception 'Original result observation fields are immutable';
  end if;

  if old.submitted_by = auth.uid() then
    raise exception 'Submitters cannot review their own result observations';
  end if;

  if new.status not in ('reviewed','disputed','matched_to_official_source','superseded') then
    raise exception 'Invalid result review transition';
  end if;
  if new.status = 'matched_to_official_source' and new.official_source_url is null then
    raise exception 'A matched result requires an official source URL';
  end if;

  new.reviewed_by := auth.uid();
  new.reviewed_at := now();
  return new;
end;
$$;

drop trigger if exists result_review_guard on public.result_observations;
create trigger result_review_guard
before update on public.result_observations
for each row execute function public.guard_result_review_update();

-- Append-only audit protection. No authenticated/anonymous client receives
-- INSERT, UPDATE or DELETE rights on audit_events.
revoke insert, update, delete, truncate on public.audit_events from anon, authenticated;

create or replace function public.prevent_audit_mutation()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog, public
as $$
begin
  raise exception 'ONEC audit events are append-only';
end;
$$;

drop trigger if exists audit_events_no_mutation on public.audit_events;
create trigger audit_events_no_mutation
before update or delete on public.audit_events
for each row execute function public.prevent_audit_mutation();

create or replace function public.write_onec_audit_event()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_row jsonb;
  v_old jsonb;
  v_new jsonb;
  v_id text;
  v_jurisdiction uuid;
begin
  if tg_op = 'INSERT' then
    v_new := to_jsonb(new);
    v_row := v_new;
  elsif tg_op = 'UPDATE' then
    v_old := to_jsonb(old);
    v_new := to_jsonb(new);
    v_row := v_new;
  else
    v_old := to_jsonb(old);
    v_row := v_old;
  end if;

  v_id := coalesce(v_row->>'id', v_row->>'code');
  begin
    v_jurisdiction := nullif(v_row->>'jurisdiction_id','')::uuid;
  exception when invalid_text_representation then
    v_jurisdiction := null;
  end;

  -- Avoid copying free-text descriptions, private review notes and contact data
  -- into the audit stream. Keep identifiers, status transitions and provenance.
  if v_old is not null then
    v_old := v_old - 'description' - 'review_note' - 'phone';
  end if;
  if v_new is not null then
    v_new := v_new - 'description' - 'review_note' - 'phone';
  end if;

  insert into public.audit_events(
    actor_user_id, action, table_name, record_id, jurisdiction_id,
    before_data, after_data, request_id
  ) values (
    auth.uid(),
    lower(tg_op),
    tg_table_name,
    v_id,
    v_jurisdiction,
    v_old,
    v_new,
    nullif(current_setting('request.headers', true), '')::jsonb->>'x-request-id'
  );

  if tg_op = 'DELETE' then return old; end if;
  return new;
end;
$$;

revoke all on function public.write_onec_audit_event() from public;
revoke all on function public.prevent_audit_mutation() from public;
revoke all on function public.guard_evidence_review_update() from public;
revoke all on function public.guard_result_review_update() from public;

drop trigger if exists audit_jurisdictions on public.jurisdictions;
create trigger audit_jurisdictions after insert or update or delete on public.jurisdictions
for each row execute function public.write_onec_audit_event();
drop trigger if exists audit_memberships on public.workspace_memberships;
create trigger audit_memberships after insert or update or delete on public.workspace_memberships
for each row execute function public.write_onec_audit_event();
drop trigger if exists audit_election_cycles on public.election_cycles;
create trigger audit_election_cycles after insert or update or delete on public.election_cycles
for each row execute function public.write_onec_audit_event();
drop trigger if exists audit_elections on public.elections;
create trigger audit_elections after insert or update or delete on public.elections
for each row execute function public.write_onec_audit_event();
drop trigger if exists audit_candidates on public.candidates;
create trigger audit_candidates after insert or update or delete on public.candidates
for each row execute function public.write_onec_audit_event();
drop trigger if exists audit_polling_units on public.polling_units;
create trigger audit_polling_units after insert or update or delete on public.polling_units
for each row execute function public.write_onec_audit_event();
drop trigger if exists audit_evidence_records on public.evidence_records;
create trigger audit_evidence_records after insert or update or delete on public.evidence_records
for each row execute function public.write_onec_audit_event();
drop trigger if exists audit_result_observations on public.result_observations;
create trigger audit_result_observations after insert or update or delete on public.result_observations
for each row execute function public.write_onec_audit_event();
drop trigger if exists audit_incident_reports on public.incident_reports;
create trigger audit_incident_reports after insert or update or delete on public.incident_reports
for each row execute function public.write_onec_audit_event();

commit;
