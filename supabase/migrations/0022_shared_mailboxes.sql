alter table public.employees
  add column if not exists record_type text not null default 'employee',
  add column if not exists mailbox_email text,
  add column if not exists representative_employee_id uuid references public.employees(id) on delete set null,
  add column if not exists mailbox_status text;

alter table public.employees drop constraint if exists employees_record_type_check;
alter table public.employees add constraint employees_record_type_check check (record_type in ('employee', 'shared_mailbox'));

alter table public.employees drop constraint if exists employees_mailbox_status_check;
alter table public.employees add constraint employees_mailbox_status_check check (mailbox_status is null or mailbox_status in ('active', 'inactive'));

update public.employees
set record_type = 'shared_mailbox', mailbox_status = 'active'
where upper(trim(name)) = 'AIRA RESIDENCE';

notify pgrst, 'reload schema';
