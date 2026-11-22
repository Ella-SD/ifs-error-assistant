-- Undo 0059. Revert the index.html agreement change FIRST, otherwise consultants
-- would be stuck on the "accept the agreement" screen.
drop function if exists accept_consultant_agreement(text);
alter table consultant_profiles
  drop column if exists agreement_accepted_at,
  drop column if exists agreement_version;
