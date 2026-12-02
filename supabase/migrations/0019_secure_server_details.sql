-- Server configuration data must be available only to active IT Asset admins.
alter table public.server_details enable row level security;

drop policy if exists "server_details_v1_read" on public.server_details;
drop policy if exists "server_details_v1_write" on public.server_details;
drop policy if exists server_details_admin_all on public.server_details;

create policy server_details_admin_all
  on public.server_details
  for all
  using (public.is_asset_admin())
  with check (public.is_asset_admin());

notify pgrst, 'reload schema';
