-- Run this in the Supabase dashboard: SQL Editor > New query.
-- Run it first. It is safe to run again.
--
-- The main tables: the destinations, and what they point to. Each of these is
-- stored once and can be added or edited in the Table Editor:
--
--   currencies  EUR, USD ...      one row each; many countries can share one
--   languages   French, English   one row each; many countries can share one
--   countries   France, Peru ...  name is unique; has a photo and a display order
--   cities      Paris, Cusco ...  belong to a country; unique inside it
--   categories  Beaches, City ... the filter chips; name is unique, has an order
--
-- Ratings are not stored: the app works them out from the reviews. Photos,
-- prices and offers are in destination_images.sql, listings.sql and offers.sql.
--
-- While there are no destinations the app shows its built-in samples.

-- 1. What destinations point to ------------------------------------------------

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

-- 2. Destinations -------------------------------------------------------------

create table if not exists public.destinations (
  id          text primary key,
  name        text not null,
  city_id     bigint references public.cities (id) on delete set null,
  country_id  bigint references public.countries (id) on delete set null,
  category_id bigint references public.categories (id) on delete set null,
  lat         double precision not null,
  lng         double precision not null,
  description text not null,
  best_time   text not null,
  time_zone   text not null,
  tip         text not null
);

-- A city must be in its country. The country is filled in from the city when
-- you leave it empty.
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

-- 3. The sample data ----------------------------------------------------------
-- Added only while there are no destinations, so running this file again never
-- brings back something you renamed or deleted.

do $$
begin
  if exists (select 1 from public.destinations) then
    return;
  end if;

  insert into public.currencies (code, name) values
  ('THB', 'Thai baht'),
  ('IDR', 'Indonesian rupiah'),
  ('EUR', 'Euro'),
  ('TRY', 'Turkish lira'),
  ('JPY', 'Japanese yen'),
  ('MVR', 'Maldivian rufiyaa'),
  ('PEN', 'Peruvian sol')
  on conflict do nothing;

  insert into public.languages (name) values
  ('Thai'),
  ('Indonesian'),
  ('Balinese'),
  ('French'),
  ('Turkish'),
  ('Japanese'),
  ('Greek'),
  ('Dhivehi'),
  ('Spanish'),
  ('Quechua')
  on conflict do nothing;

  insert into public.countries (name, image_url, currency_code) values
  ('Thailand', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/60/Phuket_Aerial.jpg/960px-Phuket_Aerial.jpg', 'THB'),
  ('Indonesia', 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?auto=format&fit=crop&w=900&q=75', 'IDR'),
  ('France', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1f/Aerial_image_of_Ch%C3%A2teau_de_Chambord_%28view_from_the_southeast%29.jpg/960px-Aerial_image_of_Ch%C3%A2teau_de_Chambord_%28view_from_the_southeast%29.jpg', 'EUR'),
  ('Turkey', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/59/Cappadocia_balloon_trip%2C_Ortahisar_Castle_%2811893715185%29.jpg/960px-Cappadocia_balloon_trip%2C_Ortahisar_Castle_%2811893715185%29.jpg', 'TRY'),
  ('Japan', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ae/Kiyomizu-dera%2C_Kyoto%2C_November_2016_-02.jpg/960px-Kiyomizu-dera%2C_Kyoto%2C_November_2016_-02.jpg', 'JPY'),
  ('Greece', 'https://images.unsplash.com/photo-1570077188670-e3a8d69ac5ff?auto=format&fit=crop&w=900&q=75', 'EUR'),
  ('Maldives', 'https://images.unsplash.com/photo-1514282401047-d79a71a590e8?auto=format&fit=crop&w=900&q=75', 'MVR'),
  ('Peru', 'https://images.unsplash.com/photo-1587595431973-160d0d94add1?auto=format&fit=crop&w=900&q=75', 'PEN')
  on conflict do nothing;

  insert into public.country_languages (country_id, language_id, sort_order)
  select c.id, l.id, v.sort_order
  from (values
    ('Thailand', 'Thai', 0),
    ('Indonesia', 'Indonesian', 0),
    ('Indonesia', 'Balinese', 1),
    ('France', 'French', 0),
    ('Turkey', 'Turkish', 0),
    ('Japan', 'Japanese', 0),
    ('Greece', 'Greek', 0),
    ('Maldives', 'Dhivehi', 0),
    ('Peru', 'Spanish', 0),
    ('Peru', 'Quechua', 1)
  ) as v(country, language, sort_order)
  join public.countries c on c.name = v.country
  join public.languages l on l.name = v.language
  on conflict do nothing;

  insert into public.cities (country_id, name)
  select c.id, v.city
  from (values
    ('Thailand', 'Phuket'),
    ('Indonesia', 'Bali'),
    ('France', 'Paris'),
    ('France', 'Loire Valley'),
    ('France', 'Nice'),
    ('France', 'Normandy'),
    ('Turkey', 'Nevşehir'),
    ('Japan', 'Kyoto'),
    ('Greece', 'Santorini'),
    ('Maldives', 'Malé'),
    ('Peru', 'Cusco')
  ) as v(country, city)
  join public.countries c on c.name = v.country
  on conflict do nothing;

  insert into public.categories (name, sort_order) values
  ('Mountains', 1),
  ('Islands', 2),
  ('Beaches', 3),
  ('Historical', 4),
  ('City', 5),
  ('Cultural', 6)
  on conflict do nothing;

  insert into public.destinations
    (id, name, city_id, country_id, category_id, lat, lng, description,
     best_time, time_zone, tip)
  select v.id, v.name, ci.id, co.id, cat.id, v.lat, v.lng, v.description,
         v.best_time, v.time_zone, v.tip
  from (values
    ('phuket', 'Phuket', 'Phuket', 'Thailand', 'Islands',
     7.8804, 98.3923,
     'Thailand''s largest island mixes warm turquoise water, limestone headlands and a lively old town. Spend the morning island hopping and the evening at a night market.',
     'Nov to Apr', 'UTC+7',
     'Agree on a taxi fare before you get in.'),
    ('bali', 'Bali', 'Bali', 'Indonesia', 'Beaches',
     -8.4095, 115.1889,
     'Rice terraces, sea temples and surf beaches sit within a few hours of each other. Ubud is the calm cultural heart of the island.',
     'Apr to Oct', 'UTC+8',
     'Bring a sarong for temple visits.'),
    ('eiffel', 'Eiffel Tower', 'Paris', 'France', 'City',
     48.8584, 2.2945,
     'The iron landmark of Paris, with three visitor levels and wide views over the Seine. It sparkles for a few minutes every hour after dark.',
     'Apr to Jun', 'UTC+1',
     'Book a timed ticket to skip the longest queue.'),
    ('louvre', 'Louvre Museum', 'Paris', 'France', 'Cultural',
     48.8606, 2.3376,
     'A former royal palace holding one of the largest art collections in the world, entered through its glass pyramid.',
     'Oct to Mar', 'UTC+1',
     'Pick two or three wings; you cannot see it all in a day.'),
    ('chambord', 'Château de Chambord', 'Loire Valley', 'France', 'Historical',
     47.6161, 1.517,
     'A Renaissance castle known for its double spiral staircase and a roofline crowded with towers and chimneys.',
     'May to Sep', 'UTC+1',
     'Rent a bike to explore the surrounding forest.'),
    ('riviera', 'French Riviera', 'Nice', 'France', 'Beaches',
     43.7102, 7.262,
     'A sunny stretch of Mediterranean coast with hilltop villages, pebble beaches and the old streets of Nice.',
     'May to Sep', 'UTC+1',
     'The coastal train is cheaper and faster than driving.'),
    ('mont-saint-michel', 'Mont Saint-Michel', 'Normandy', 'France', 'Historical',
     48.6361, -1.5115,
     'A medieval abbey on a tidal island. At high tide the sea surrounds it; at low tide the sands stretch to the horizon.',
     'Apr to Oct', 'UTC+1',
     'Check the tide times before walking on the bay.'),
    ('cappadocia', 'Cappadocia', 'Nevşehir', 'Turkey', 'Mountains',
     38.6431, 34.8289,
     'Valleys of soft volcanic rock carved into chimneys, churches and cave homes, best seen from a balloon at sunrise.',
     'Apr to Jun', 'UTC+3',
     'Plan the balloon for your first morning in case of wind.'),
    ('kyoto', 'Kyoto Temples', 'Kyoto', 'Japan', 'Cultural',
     35.0116, 135.7681,
     'Wooden temples, quiet gardens and old teahouse streets in Japan''s former capital.',
     'Mar to May, Nov', 'UTC+9',
     'Visit popular temples right at opening time.'),
    ('santorini', 'Santorini', 'Santorini', 'Greece', 'Islands',
     36.3932, 25.4615,
     'White villages perched on the rim of a flooded volcano, famous for long orange sunsets.',
     'May, Jun, Sep', 'UTC+2',
     'Stay in Fira for the easiest bus connections.'),
    ('maldives', 'Maldives Atolls', 'Malé', 'Maldives', 'Islands',
     4.1755, 73.5093,
     'Low coral islands ringed by clear lagoons, with reef snorkelling straight from the beach.',
     'Dec to Apr', 'UTC+5',
     'Check seaplane transfer costs before choosing a resort.'),
    ('machu-picchu', 'Machu Picchu', 'Cusco', 'Peru', 'Mountains',
     -13.1631, -72.545,
     'An Inca citadel on a mountain ridge above the Urubamba river, reached by train or on a multi-day trek.',
     'May to Sep', 'UTC-5',
     'Spend two days in Cusco first to adjust to the altitude.')
  ) as v(id, name, city, country, category, lat, lng, description, best_time,
         time_zone, tip)
  join public.countries co on co.name = v.country
  join public.cities ci on ci.country_id = co.id and ci.name = v.city
  join public.categories cat on cat.name = v.category;
end $$;

-- 4. Who can read and write ----------------------------------------------------
-- Everyone may read. Nobody can write from the app: add, edit and delete rows
-- in the dashboard (or from an admin app that uses the service role on a
-- server, never inside a phone app).

alter table public.destinations enable row level security;

drop policy if exists "Destinations are public" on public.destinations;
create policy "Destinations are public"
  on public.destinations for select
  using (true);

grant select on public.destinations to anon, authenticated;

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
