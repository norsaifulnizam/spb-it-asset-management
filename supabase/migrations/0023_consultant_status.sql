alter table public.consultants add column if not exists status text not null default 'current';
alter table public.consultants add column if not exists departure_reason text;
alter table public.consultants add constraint consultants_status_check check (status in ('current', 'former'));
alter table public.consultants add constraint consultants_departure_reason_check check (departure_reason is null or departure_reason in ('resigned', 'end_contract'));
notify pgrst, 'reload schema';
