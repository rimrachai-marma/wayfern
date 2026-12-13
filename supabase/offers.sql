-- Run this in the Supabase dashboard: SQL Editor > New query.
--
-- Offers: a percentage off, set in one place instead of on every listing. An
-- offer can be for every place, for one country, or for one destination, and can
-- run between two dates. Run it after schema.sql, listings.sql and countries.sql.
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

-- An earlier copy of this file had no kind column.
alter table public.offers
  add column if not exists kind text
  check (kind in ('hotel', 'activity', 'package', 'transport'));

-- 2. Move the offers you have today ----------------------------------------------
-- Only when the table is still empty. Each destination keeps the offer it had
-- (taken from its hotels, or from the destination itself in an older database),
-- so nothing you show today disappears. Replace them with one offer for
-- everything whenever you like.

do $$
begin
  if exists (select 1 from public.offers) then
    return;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'listings'
      and column_name = 'discount'
  ) then
    execute $q$
      insert into public.offers (name, percent, scope, destination_id)
      select 'Offer on ' || d.name, max(l.discount), 'destination', d.id
      from public.listings l
      join public.destinations d on d.id = l.destination_id
      where l.discount > 0
      group by d.id, d.name
    $q$;
  elsif exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'destinations'
      and column_name = 'discount'
  ) then
    execute $q$
      insert into public.offers (name, percent, scope, destination_id)
      select 'Offer on ' || name, discount, 'destination', id
      from public.destinations
      where discount > 0
    $q$;
  end if;
end $$;

-- The listings no longer carry an offer of their own.
alter table public.listings drop column if exists discount;

-- 3. Who can read and write ------------------------------------------------------

alter table public.offers enable row level security;

drop policy if exists "Offers are public" on public.offers;
create policy "Offers are public"
  on public.offers for select using (true);

grant select on public.offers to anon, authenticated;
