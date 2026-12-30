-- Complete database setup. Safe to run more than once.
create table if not exists public.homes (
  slug text primary key check (slug ~ '^[a-z0-9-]{3,30}$'),
  user_id uuid not null unique default auth.uid() references auth.users on delete cascade
);

create table if not exists public.gifts (
  id bigint generated always as identity primary key,
  name text not null check (char_length(name) <= 40),
  hint text not null check (char_length(hint) <= 120),
  message text not null check (char_length(message) <= 400),
  spot int not null
);
alter table public.gifts add column if not exists home text references public.homes on delete cascade;

-- 15 hiding places (0 to 14)
alter table public.gifts drop constraint if exists gifts_spot_check;
alter table public.gifts add constraint gifts_spot_check check (spot between 0 and 14);

alter table public.homes enable row level security;
alter table public.gifts enable row level security;
grant select, insert on public.homes to authenticated;
grant insert on public.gifts to anon, authenticated;
grant select on public.gifts to authenticated;

drop policy if exists "see my home" on public.homes;
create policy "see my home" on public.homes
  for select to authenticated using (user_id = auth.uid());
drop policy if exists "create my home" on public.homes;
create policy "create my home" on public.homes
  for insert to authenticated with check (user_id = auth.uid());

drop policy if exists "only me can read" on public.gifts;
drop policy if exists "read gifts in my home" on public.gifts;
create policy "read gifts in my home" on public.gifts
  for select to authenticated using (
    exists (select 1 from public.homes h where h.slug = gifts.home and h.user_id = auth.uid())
  );
drop policy if exists "anyone can hide a gift" on public.gifts;
create policy "anyone can hide a gift" on public.gifts
  for insert to anon, authenticated with check (home is not null);

-- Lets visitors see which places are taken, and nothing else
create or replace function public.taken_spots(h text)
returns setof int
language sql stable security definer set search_path = ''
as $$ select distinct spot from public.gifts where home = h $$;
grant execute on function public.taken_spots(text) to anon, authenticated;
