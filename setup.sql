create table public.gifts (
  id bigint generated always as identity primary key,
  name text not null check (char_length(name) <= 40),
  hint text not null check (char_length(hint) <= 120),
  message text not null check (char_length(message) <= 400),
  spot int not null check (spot between 0 and 6)
);
alter table public.gifts enable row level security;
grant insert on public.gifts to anon, authenticated;
grant select on public.gifts to authenticated;
create policy "anyone can hide a gift" on public.gifts
  for insert to anon, authenticated with check (true);
-- Replace with YOUR email before running
create policy "only me can read" on public.gifts
  for select to authenticated using (auth.jwt() ->> 'email' = 'YOUR_EMAIL');
