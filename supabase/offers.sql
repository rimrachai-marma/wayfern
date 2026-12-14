-- Run this in the Supabase dashboard: SQL Editor > New query.
--
-- Offers: a percentage off, set in one place instead of on every listing. An
-- offer can be for every place, for one country, or for one destination, and can
-- run between two dates. Run it after schema.sql, listings.sql.
-- It is safe to run again.
--
-- How the app uses them:
--   * Every hotel, activity, package and ride gets the best offer that is running
--     today for its destination. Offers never add up: the biggest one wins.
--   * An offer can be limited to one kind of listing (for example hotels only).
--     Leave kind empty for every kind.
--   * A destination shows "up to N% off" from the best offer among its hotels.
--
-- Add, edit and switch off offers in the dashboard (or from an admin app that
-- uses the service role on a server, never inside a phone app).

-- 1. The table ------------------------------------------------------------------

create table if not exists public.offers (
  id             bigint generated always as identity primary key,
  name           text not null,
  percent        integer not null check (percent between 1 and 100),
  -- 'all' = every place, 'country' = one country, 'destination' = one place.
  scope          text not null default 'all'
                 check (scope in ('all', 'country', 'destination')),
  country_id     bigint references public.countries (id) on delete cascade,
  destination_id text references public.destinations (id) on delete cascade,
  -- Which kind of listing it is for: 'hotel', 'activity', 'package' or
  -- 'transport'. Leave empty for every kind.
  kind           text
                 check (kind in ('hotel', 'activity', 'package', 'transport')),
  -- Both days are included. Leave empty for no limit.
  starts_on      date,
  ends_on        date,
  -- A switch to turn an offer off without deleting it.
  is_active      boolean not null default true,
  check (starts_on is null or ends_on is null or ends_on >= starts_on),
  -- The country or destination must match the scope.
  check (
    (scope = 'all' and country_id is null and destination_id is null)
    or (scope = 'country' and country_id is not null
        and destination_id is null)
    or (scope = 'destination' and destination_id is not null
        and country_id is null)
  )
);

-- 2. The sample offers --------------------------------------------------------
-- Only while there are no offers. Replace them with one offer for everything
-- whenever you like.

insert into public.offers (name, percent, scope, destination_id)
select 'Offer on ' || d.name, v.percent, 'destination', d.id
from (values
  ('phuket', 20),
  ('bali', 20),
  ('eiffel', 20),
  ('louvre', 20),
  ('chambord', 20),
  ('riviera', 20),
  ('mont-saint-michel', 20),
  ('cappadocia', 15),
  ('santorini', 10),
  ('maldives', 25)
) as v(destination_id, percent)
join public.destinations d on d.id = v.destination_id
where not exists (select 1 from public.offers);

-- 3. Who can read and write ------------------------------------------------------

alter table public.offers enable row level security;

drop policy if exists "Offers are public" on public.offers;
create policy "Offers are public"
  on public.offers for select using (true);

grant select on public.offers to anon, authenticated;
