-- Run this in the Supabase dashboard: SQL Editor > New query.
-- It stores each user's trips.

create table if not exists public.trips (
  id         text not null,
  -- Filled in by the database from whoever is logged in.
  user_id    uuid not null default auth.uid()
             references auth.users (id) on delete cascade,
  name       text not null,
  start_date date not null,
  -- A list of days, each a list of destination ids: [["bali"], [], ["kyoto"]]
  days       jsonb not null,
  created_at timestamptz not null default now(),
  primary key (user_id, id)
);

-- Row level security: a logged-in user can only touch their own rows.
alter table public.trips enable row level security;

grant select, insert, update, delete on public.trips to authenticated;

drop policy if exists "Read own trips" on public.trips;
create policy "Read own trips"
  on public.trips for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Add own trips" on public.trips;
create policy "Add own trips"
  on public.trips for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Change own trips" on public.trips;
create policy "Change own trips"
  on public.trips for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Delete own trips" on public.trips;
create policy "Delete own trips"
  on public.trips for delete to authenticated
  using ((select auth.uid()) = user_id);
