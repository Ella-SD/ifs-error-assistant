-- ============================================================================
-- Record each consultant's acceptance of the Consultant Agreement.
--
-- index.html asks every consultant (new applicants via a required checkbox,
-- existing consultants via a one-time prompt) to accept the version published
-- in legal.html, then calls accept_consultant_agreement(version). The
-- timestamp is set here by the database, not by the browser.
--
-- Run BEFORE the index.html change goes live (the new page reads these
-- columns and calls this function). Purely additive: nothing existing changes.
-- Undo: supabase/rollback/0059_undo.sql
-- ============================================================================

alter table consultant_profiles
  add column if not exists agreement_version     text,
  add column if not exists agreement_accepted_at timestamptz;

create or replace function accept_consultant_agreement(p_version text)
returns void language plpgsql security definer set search_path = public as $$
declare v_user uuid := auth.uid();
begin
  if v_user is null then raise exception 'not authenticated'; end if;
  if p_version is null or btrim(p_version) = '' or length(p_version) > 40 then
    raise exception 'invalid agreement version';
  end if;
  update consultant_profiles
     set agreement_version = btrim(p_version), agreement_accepted_at = now(), updated_at = now()
   where user_id = v_user;
  if not found then raise exception 'not a consultant'; end if;
end $$;

revoke all on function accept_consultant_agreement(text) from public, anon;
grant execute on function accept_consultant_agreement(text) to authenticated;
