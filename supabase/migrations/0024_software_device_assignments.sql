-- Device assignments are stored independently so existing user assignments remain intact.
alter table public.software_licenses
  add column if not exists assignment_basis text not null default 'user';

alter table public.software_licenses
  add constraint software_licenses_assignment_basis_check
  check (assignment_basis in ('user', 'device'));

create table if not exists public.software_device_assignments (
  id uuid primary key default gen_random_uuid(),
  software_license_id uuid not null references public.software_licenses(id) on delete cascade,
  asset_id uuid not null references public.assets(id) on delete restrict,
  assigned_at timestamptz not null default now(),
  unique (software_license_id, asset_id)
);

create or replace function public.check_software_device_seat()
returns trigger language plpgsql set search_path = public as $$
declare
  seat_limit integer;
  basis text;
begin
  select total_seats, assignment_basis into seat_limit, basis
  from public.software_licenses where id = new.software_license_id for update;
  if basis is distinct from 'device' then
    raise exception 'This licence is not configured for devices';
  end if;
  if (select count(*) from public.software_device_assignments where software_license_id = new.software_license_id) >= seat_limit then
    raise exception 'No device seats are available';
  end if;
  return new;
end $$;

create trigger software_device_seat_check before insert on public.software_device_assignments
for each row execute function public.check_software_device_seat();

alter table public.software_device_assignments enable row level security;
create policy software_device_assignments_admin_all on public.software_device_assignments
  for all using (public.is_asset_admin()) with check (public.is_asset_admin());

notify pgrst, 'reload schema';
