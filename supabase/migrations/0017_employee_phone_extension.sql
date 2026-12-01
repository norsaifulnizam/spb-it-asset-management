alter table public.employees
  add column if not exists phone_extension text;

notify pgrst, 'reload schema';
