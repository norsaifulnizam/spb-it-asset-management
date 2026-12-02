alter table public.employees
  add column if not exists position text;

notify pgrst, 'reload schema';
