-- Run this in the Supabase dashboard: SQL Editor > New query.
-- It stores which destinations each user has saved.

create table if not exists public.favorites (
  -- Filled in by the database from whoever is logged in.
  user_id        uuid not null default auth.uid()
                 references auth.users (id) on delete cascade,
  destination_id text not null,
  created_at     timestamptz not null default now(),
  -- A destination can only be saved once per person.
  primary key (user_id, destination_id)
);

-- Row level security: a logged-in user can only touch their own rows.
alter table public.favorites enable row level security;

grant select, insert, delete on public.favorites to authenticated;

drop policy if exists "Read own favorites" on public.favorites;
create policy "Read own favorites"
  on public.favorites for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Add own favorites" on public.favorites;
create policy "Add own favorites"
  on public.favorites for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Delete own favorites" on public.favorites;
create policy "Delete own favorites"
  on public.favorites for delete to authenticated
  using ((select auth.uid()) = user_id);
