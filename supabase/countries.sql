-- Run this in the Supabase dashboard: SQL Editor > New query.
-- Run it after schema.sql and reviews.sql. It is safe to run again.
--
-- It adds countries, cities, currencies, languages and categories as tables of
-- their own,
-- so each one is stored once and an admin can add or edit them:
--
--   currencies  EUR, USD ...      one row each; many countries can share one
--   languages   French, English   one row each; many countries can share one
--   countries   France, Peru ...  name is unique; has a photo and a display order
--   cities      Paris, Cusco ...  belong to a country; unique inside it
--   categories  Beaches, City ... the filter chips; name is unique, has an order
--
-- Destinations point to a city, a country and a category. A trigger copies the
-- names, currency and languages onto the destination's text columns, which is what
-- the app reads, so nothing in the app depends on these tables being filled.

-- 1. The tables ---------------------------------------------------------------

create table if not exists public.currencies (
  code   text primary key check (code ~ '^[A-Z]{3}$'),
  name   text not null,
  symbol text
);
create unique index if not exists currencies_name_key
  on public.currencies (lower(name));

create table if not exists public.languages (
  id   bigint generated always as identity primary key,
  name text not null
);
create unique index if not exists languages_name_key
  on public.languages (lower(name));

create table if not exists public.countries (
  id            bigint generated always as identity primary key,
  name          text not null,
  -- The photo on the Explore card. Empty: the first destination's photo.
  image_url     text,
  -- Smaller numbers come first on the Explore screen.
  sort_order    integer not null default 0,
  is_visible    boolean not null default true,
  currency_code text references public.currencies (code)
                on update cascade on delete set null
);
create unique index if not exists countries_name_key
  on public.countries (lower(name));

-- Which languages a country speaks. sort_order puts the main one first.
create table if not exists public.country_languages (
  country_id  bigint not null references public.countries (id) on delete cascade,
  language_id bigint not null references public.languages (id) on delete restrict,
  sort_order  integer not null default 0,
  primary key (country_id, language_id)
);

create table if not exists public.cities (
  id         bigint generated always as identity primary key,
  country_id bigint not null references public.countries (id) on delete cascade,
  name       text not null
);
-- Paris in France and Paris in the USA may both exist; twice in one country may not.
create unique index if not exists cities_country_name_key
  on public.cities (country_id, lower(name));

-- The filter chips on Home, Explore and Search. "All" is added by the app.
create table if not exists public.categories (
  id         bigint generated always as identity primary key,
  name       text not null,
  -- Smaller numbers come first.
  sort_order integer not null default 0,
  is_visible boolean not null default true
);
create unique index if not exists categories_name_key
  on public.categories (lower(name));

-- 2. Destinations point to them -----------------------------------------------

alter table public.destinations
  add column if not exists country_id bigint
    references public.countries (id) on delete set null,
  add column if not exists city_id bigint
    references public.cities (id) on delete set null,
  add column if not exists category_id bigint
    references public.categories (id) on delete set null;

-- 3. Fill the tables from the destinations you already have --------------------

insert into public.currencies (code, name)
select distinct on (code) code, name
from (
  select substring(currency from '\(([A-Z]{3})\)') as code,
         trim(regexp_replace(currency, '\s*\([^)]*\)\s*$', '')) as name
  from public.destinations
) found
where code is not null
on conflict do nothing;

insert into public.languages (name)
select distinct trim(part.name)
from public.destinations d,
     unnest(string_to_array(d.language, ',')) as part(name)
where trim(part.name) <> ''
on conflict do nothing;

insert into public.countries (name, image_url, currency_code)
select d.country,
       (array_agg(d.image_url order by d.id))[1],
       (array_agg(substring(d.currency from '\(([A-Z]{3})\)') order by d.id))[1]
from public.destinations d
group by d.country
on conflict do nothing;

insert into public.country_languages (country_id, language_id, sort_order)
select distinct on (c.id, l.id) c.id, l.id, (part.ord - 1)::integer
from public.destinations d
join public.countries c on lower(c.name) = lower(d.country)
cross join lateral unnest(string_to_array(d.language, ','))
  with ordinality as part(name, ord)
join public.languages l on lower(l.name) = lower(trim(part.name))
order by c.id, l.id, part.ord
on conflict do nothing;

insert into public.cities (country_id, name)
select distinct c.id, d.city
from public.destinations d
join public.countries c on lower(c.name) = lower(d.country)
on conflict do nothing;

insert into public.categories (name, sort_order)
select distinct d.category,
       case d.category when 'Mountains' then 1 when 'Islands' then 2
                       when 'Beaches' then 3 when 'Historical' then 4
                       when 'City' then 5 when 'Cultural' then 6 else 100 end
from public.destinations d
where d.category is not null and trim(d.category) <> ''
on conflict do nothing;

update public.destinations d
set category_id = cat.id
from public.categories cat
where lower(cat.name) = lower(d.category) and d.category_id is null;

update public.destinations d
set country_id = c.id
from public.countries c
where lower(c.name) = lower(d.country) and d.country_id is null;

update public.destinations d
set city_id = ci.id
from public.cities ci
where ci.country_id = d.country_id
  and lower(ci.name) = lower(d.city)
  and d.city_id is null;

-- 4. Keep the destination's text columns in step ------------------------------
-- Pick a city (and country) on a destination and the city, country, currency
-- and languages text fills in by itself.

create or replace function public.fill_destination_place()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  city_country bigint;
begin
  if new.city_id is not null then
    select ci.name, ci.country_id
      into new.city, city_country
      from public.cities ci
      where ci.id = new.city_id;
    if new.country_id is null then
      new.country_id := city_country;
    elsif new.country_id <> city_country then
      raise exception 'That city is not in the chosen country';
    end if;
  end if;

  if new.category_id is not null then
    select cat.name into new.category
      from public.categories cat
      where cat.id = new.category_id;
  end if;

  if new.country_id is not null then
    select c.name,
           case when cur.code is null then new.currency
                else cur.name || ' (' || cur.code || ')' end,
           coalesce(
             (select string_agg(l.name, ', ' order by cl.sort_order, l.name)
                from public.country_languages cl
                join public.languages l on l.id = cl.language_id
               where cl.country_id = c.id),
             new.language)
      into new.country, new.currency, new.language
      from public.countries c
      left join public.currencies cur on cur.code = c.currency_code
      where c.id = new.country_id;
  end if;
  return new;
end;
$$;

drop trigger if exists destinations_fill_place on public.destinations;
create trigger destinations_fill_place
  before insert or update on public.destinations
  for each row execute function public.fill_destination_place();

-- Editing a country, city, currency or language touches its destinations, so
-- the copied text follows.
create or replace function public.refresh_destinations()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_table_name = 'countries' then
    update public.destinations set country_id = country_id
      where country_id = new.id;
  elsif tg_table_name = 'cities' then
    update public.destinations set city_id = city_id where city_id = new.id;
  elsif tg_table_name = 'categories' then
    update public.destinations set category_id = category_id
      where category_id = new.id;
  elsif tg_table_name = 'currencies' then
    update public.destinations set country_id = country_id
      where country_id in (
        select id from public.countries where currency_code = new.code);
  elsif tg_table_name = 'languages' then
    update public.destinations set country_id = country_id
      where country_id in (
        select country_id from public.country_languages
         where language_id = new.id);
  elsif tg_table_name = 'country_languages' then
    update public.destinations set country_id = country_id
      where country_id = case tg_op when 'DELETE' then old.country_id
                                    else new.country_id end;
  end if;
  return null;
end;
$$;

drop trigger if exists countries_refresh on public.countries;
create trigger countries_refresh
  after update of name, currency_code on public.countries
  for each row execute function public.refresh_destinations();

drop trigger if exists cities_refresh on public.cities;
create trigger cities_refresh
  after update of name on public.cities
  for each row execute function public.refresh_destinations();

drop trigger if exists categories_refresh on public.categories;
create trigger categories_refresh
  after update of name on public.categories
  for each row execute function public.refresh_destinations();

drop trigger if exists currencies_refresh on public.currencies;
create trigger currencies_refresh
  after update of name on public.currencies
  for each row execute function public.refresh_destinations();

drop trigger if exists languages_refresh on public.languages;
create trigger languages_refresh
  after update of name on public.languages
  for each row execute function public.refresh_destinations();

drop trigger if exists country_languages_refresh on public.country_languages;
create trigger country_languages_refresh
  after insert or update or delete on public.country_languages
  for each row execute function public.refresh_destinations();

-- 5. Ratings need nothing here: the app works them out from `reviews`.
--    (Run this if you ran an earlier copy of this file that made the view.)
drop view if exists public.destination_ratings;

-- 6. Who can read and write ----------------------------------------------------
-- Everyone may read. Nobody can write from the app: add, edit and delete rows
-- in the dashboard (or from an admin app that uses the service role on a
-- server, never inside a phone app).

alter table public.currencies enable row level security;
alter table public.languages enable row level security;
alter table public.countries enable row level security;
alter table public.country_languages enable row level security;
alter table public.cities enable row level security;
alter table public.categories enable row level security;

grant select on public.currencies, public.languages, public.countries,
  public.country_languages, public.cities, public.categories
  to anon, authenticated;

drop policy if exists "Currencies are public" on public.currencies;
create policy "Currencies are public"
  on public.currencies for select using (true);

drop policy if exists "Languages are public" on public.languages;
create policy "Languages are public"
  on public.languages for select using (true);

drop policy if exists "Countries are public" on public.countries;
create policy "Countries are public"
  on public.countries for select using (true);

drop policy if exists "Country languages are public" on public.country_languages;
create policy "Country languages are public"
  on public.country_languages for select using (true);

drop policy if exists "Cities are public" on public.cities;
create policy "Cities are public"
  on public.cities for select using (true);

drop policy if exists "Categories are public" on public.categories;
create policy "Categories are public"
  on public.categories for select using (true);
