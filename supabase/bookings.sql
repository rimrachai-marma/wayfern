-- Run this in the Supabase dashboard: SQL Editor > New query.
-- It stores each user's bookings.

create table if not exists public.bookings (
  id             text not null,
  -- Filled in by the database from whoever is logged in.
  user_id        uuid not null default auth.uid()
                 references auth.users (id) on delete cascade,
  destination_id text not null,
  check_in       date not null,
  check_out      date not null,
  guests         integer not null check (guests > 0),
  rooms          integer not null check (rooms >= 0),
  total          numeric(10,2) not null check (total >= 0),
  cancelled      boolean not null default false,
  listing_name   text,
  is_activity    boolean not null default false,
  created_at     timestamptz not null default now(),
  primary key (user_id, id)
);

-- Row level security: a logged-in user can only touch their own rows.
alter table public.bookings enable row level security;

grant select, insert, update on public.bookings to authenticated;

drop policy if exists "Read own bookings" on public.bookings;
create policy "Read own bookings"
  on public.bookings for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Add own bookings" on public.bookings;
create policy "Add own bookings"
  on public.bookings for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Change own bookings" on public.bookings;
create policy "Change own bookings"
  on public.bookings for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
