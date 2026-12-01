alter table public.assets
  add column if not exists extension_number text;

notify pgrst, 'reload schema';
