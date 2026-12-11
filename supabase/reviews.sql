-- Run this in the Supabase dashboard: SQL Editor > New query.
-- It stores reviews that everyone can read.

create table if not exists public.reviews (
  -- Filled in by the database from whoever is logged in.
  user_id        uuid not null default auth.uid()
                 references auth.users (id) on delete cascade,
  destination_id text not null,
  author         text not null check (char_length(author) between 1 and 80),
  rating         integer not null check (rating between 1 and 5),
  comment        text not null check (char_length(comment) between 1 and 500),
  updated_at     timestamptz not null default now(),
  -- One review per person per destination.
  primary key (user_id, destination_id)
);

alter table public.reviews enable row level security;

grant select on public.reviews to anon, authenticated;
grant insert, update, delete on public.reviews to authenticated;

-- Unlike bookings and trips, anyone may read these.
drop policy if exists "Reviews are public" on public.reviews;
create policy "Reviews are public"
  on public.reviews for select
  using (true);

-- But people can only write, change and delete their own.
drop policy if exists "Add own reviews" on public.reviews;
create policy "Add own reviews"
  on public.reviews for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Change own reviews" on public.reviews;
create policy "Change own reviews"
  on public.reviews for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Delete own reviews" on public.reviews;
create policy "Delete own reviews"
  on public.reviews for delete to authenticated
  using ((select auth.uid()) = user_id);
