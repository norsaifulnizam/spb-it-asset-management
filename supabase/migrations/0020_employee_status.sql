-- Keeps former staff and MSS records for asset and software audit history.
alter table public.employees
  add column if not exists employment_status text not null default 'active',
  add column if not exists departure_reason text;

alter table public.employees
  drop constraint if exists employees_employment_status_check;
alter table public.employees
  add constraint employees_employment_status_check
  check (employment_status in ('active', 'former_staff', 'mss'));

alter table public.employees
  drop constraint if exists employees_departure_reason_check;
alter table public.employees
  add constraint employees_departure_reason_check
  check (departure_reason is null or departure_reason in ('resigned', 'end_contract'));

update public.employees
set employment_status = 'active'
where employment_status is null;

notify pgrst, 'reload schema';
