-- Run this in the Supabase dashboard: SQL Editor > New query.
--
-- Removes the columns of `destinations` that only repeat what other tables
-- know, or that the app works out itself:
--
--   city, country, category   -> now read through city_id, country_id,
--                                category_id
--   currency, language        -> now read from the country's currency and
--                                languages
--   rating, reviews           -> now worked out from the `reviews` table
--   price, discount           -> now the "from" price of the destination's
--                                hotel listings, and the offers table
--
-- RUN IT ONLY AFTER every phone has the new app. Earlier versions of the app
-- read these columns and stop on the loading screen without them.
-- Run listings.sql, countries.sql and offers.sql first. Safe to run again.

-- Stop here if the offers table does not exist yet: dropping
-- destinations.discount would lose the offers. (Run offers.sql first.)
do $$
begin
  if to_regclass('public.offers') is null then
    raise exception 'Run supabase/offers.sql first: the offers move to the offers table';
  end if;
end $$;

-- Stop here if a destination is not linked yet: its text would be lost.
do $$
declare
  unlinked text;
begin
  select string_agg(id, ', ') into unlinked
  from public.destinations
  where city_id is null or country_id is null or category_id is null;
  if unlinked is not null then
    raise exception
      'Link these destinations to a city, country and category first: %',
      unlinked;
  end if;
end $$;

-- The copying triggers are not needed any more.
drop trigger if exists destinations_fill_place on public.destinations;
drop trigger if exists countries_refresh on public.countries;
drop trigger if exists cities_refresh on public.cities;
drop trigger if exists categories_refresh on public.categories;
drop trigger if exists currencies_refresh on public.currencies;
drop trigger if exists languages_refresh on public.languages;
drop trigger if exists country_languages_refresh on public.country_languages;
drop function if exists public.refresh_destinations();
drop function if exists public.fill_destination_place();

alter table public.destinations
  drop column if exists city,
  drop column if exists country,
  drop column if exists category,
  drop column if exists currency,
  drop column if exists language,
  drop column if exists rating,
  drop column if exists reviews,
  drop column if exists price,
  drop column if exists discount;

-- Keep the one rule that still matters: a city must be in its country. The
-- country is filled in from the city when you leave it empty.
create or replace function public.check_destination_place()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  city_country bigint;
begin
  if new.city_id is not null then
    select ci.country_id into city_country
      from public.cities ci
      where ci.id = new.city_id;
    if new.country_id is null then
      new.country_id := city_country;
    elsif new.country_id <> city_country then
      raise exception 'That city is not in the chosen country';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists destinations_check_place on public.destinations;
create trigger destinations_check_place
  before insert or update on public.destinations
  for each row execute function public.check_destination_place();
