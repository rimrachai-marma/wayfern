-- Run this in the Supabase dashboard: SQL Editor > New query.
--
-- Photos of a destination: as many as you like, in the order you choose. The
-- FIRST one (lowest sort_order) is the cover, shown on cards and at the top of
-- the destination page; they all appear in the page's photo slider.
--
-- Run it after schema.sql, reviews.sql, listings.sql and offers.sql. It is safe
-- to run again. The end of the file adds the destination search.
--
--   * Each sample place gets a cover photo, unless it already has photos.
--   * A few extra photos per place are added from Wikimedia Commons (free
--     licences); credit says who took each one, shown with the photo.
--
-- Add, reorder and hide photos in the dashboard: Table Editor > destination_images.

create table if not exists public.destination_images (
  id             bigint generated always as identity primary key,
  destination_id text not null references public.destinations (id)
                 on delete cascade,
  url            text not null check (url like 'http%'),
  -- Who took it and the licence, shown with the photo. Optional.
  credit         text,
  -- 0 or the lowest number is the cover; the others follow in this order.
  sort_order     integer not null default 0,
  is_visible     boolean not null default true
);

create index if not exists destination_images_order_idx
  on public.destination_images (destination_id, sort_order);

-- The same photo is not added twice to one place (also makes seeding safe).
create unique index if not exists destination_images_unique_idx
  on public.destination_images (destination_id, url);

-- The cover photos, only for places that have no photo yet.
insert into public.destination_images (destination_id, url, sort_order)
select v.destination_id, v.url, 0
from (values
  ('phuket', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/60/Phuket_Aerial.jpg/960px-Phuket_Aerial.jpg'),
  ('bali', 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?auto=format&fit=crop&w=900&q=75'),
  ('eiffel', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/85/Tour_Eiffel_Wikimedia_Commons_%28cropped%29.jpg/960px-Tour_Eiffel_Wikimedia_Commons_%28cropped%29.jpg'),
  ('louvre', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/66/Louvre_Museum_Wikimedia_Commons.jpg/960px-Louvre_Museum_Wikimedia_Commons.jpg'),
  ('chambord', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1f/Aerial_image_of_Ch%C3%A2teau_de_Chambord_%28view_from_the_southeast%29.jpg/960px-Aerial_image_of_Ch%C3%A2teau_de_Chambord_%28view_from_the_southeast%29.jpg'),
  ('riviera', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/57/%C3%88ze_und_Cap_Ferrat-Grande_Corniche.jpg/960px-%C3%88ze_und_Cap_Ferrat-Grande_Corniche.jpg'),
  ('mont-saint-michel', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/78/Mont-Saint-Michel_vu_du_ciel.jpg/960px-Mont-Saint-Michel_vu_du_ciel.jpg'),
  ('cappadocia', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/59/Cappadocia_balloon_trip%2C_Ortahisar_Castle_%2811893715185%29.jpg/960px-Cappadocia_balloon_trip%2C_Ortahisar_Castle_%2811893715185%29.jpg'),
  ('kyoto', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ae/Kiyomizu-dera%2C_Kyoto%2C_November_2016_-02.jpg/960px-Kiyomizu-dera%2C_Kyoto%2C_November_2016_-02.jpg'),
  ('santorini', 'https://images.unsplash.com/photo-1570077188670-e3a8d69ac5ff?auto=format&fit=crop&w=900&q=75'),
  ('maldives', 'https://images.unsplash.com/photo-1514282401047-d79a71a590e8?auto=format&fit=crop&w=900&q=75'),
  ('machu-picchu', 'https://images.unsplash.com/photo-1587595431973-160d0d94add1?auto=format&fit=crop&w=900&q=75')
) as v(destination_id, url)
where exists (select 1 from public.destinations d where d.id = v.destination_id)
  and not exists (
    select 1 from public.destination_images i
    where i.destination_id = v.destination_id
  )
on conflict (destination_id, url) do nothing;

-- Extra photos (Wikimedia Commons, free licences). Skipped for any destination
-- you do not have.
insert into public.destination_images (destination_id, url, credit, sort_order)
select v.destination_id, v.url, v.credit, v.sort_order
from (values
  ('phuket', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/df/Puerto_de_Phuket%2C_Tailandia%2C_2013-08-19%2C_DD_02.JPG/960px-Puerto_de_Phuket%2C_Tailandia%2C_2013-08-19%2C_DD_02.JPG', 'Diego Delso, CC BY-SA 3.0', 1),
  ('phuket', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f1/Puerto_de_Phuket%2C_Tailandia%2C_2013-08-19%2C_DD_05.JPG/960px-Puerto_de_Phuket%2C_Tailandia%2C_2013-08-19%2C_DD_05.JPG', 'Diego Delso, CC BY-SA 3.0', 2),
  ('bali', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e0/Sunset%2C_Kuta%2C_Bali%2C_Indonesia%2C_20220825_1755_0879.jpg/960px-Sunset%2C_Kuta%2C_Bali%2C_Indonesia%2C_20220825_1755_0879.jpg', 'Jakub Hałun, CC BY-SA 4.0', 1),
  ('bali', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3b/Mount_Lempuyang%2C_Bali%2C_Indonesia.jpg/960px-Mount_Lempuyang%2C_Bali%2C_Indonesia.jpg', 'Vyacheslav Argenberg, CC BY 4.0', 2),
  ('bali', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/88/Bali%2C_Rice_fields%2C_Rice_terraces_in_East_Bali%2C_Indonesia.jpg/960px-Bali%2C_Rice_fields%2C_Rice_terraces_in_East_Bali%2C_Indonesia.jpg', 'Vyacheslav Argenberg, CC BY 4.0', 3),
  ('eiffel', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0e/Champ_de_Mars_from_the_Eiffel_Tower_-_July_2006_edit.jpg/960px-Champ_de_Mars_from_the_Eiffel_Tower_-_July_2006_edit.jpg', 'Diliff, edited by Fir0002, CC BY 2.5', 1),
  ('eiffel', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/de/Eiffel_Tower_and_Pont_Alexandre_III_at_night.jpg/960px-Eiffel_Tower_and_Pont_Alexandre_III_at_night.jpg', 'Getfunky Paris, CC BY 2.0', 2),
  ('eiffel', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b7/Paris_-_The_Eiffel_Tower_in_spring_-_2307.jpg/960px-Paris_-_The_Eiffel_Tower_in_spring_-_2307.jpg', 'Jorge Royan, CC BY-SA 3.0', 3),
  ('louvre', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/28/Cour_Napol%C3%A9on_at_night_-_Louvre.jpg/960px-Cour_Napol%C3%A9on_at_night_-_Louvre.jpg', 'Benh LIEU SONG, CC BY 2.5', 1),
  ('louvre', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/82/Louvre_Cour_Carree.jpg/960px-Louvre_Cour_Carree.jpg', 'Benh LIEU SONG, CC BY-SA 3.0', 2),
  ('louvre', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a2/Louvre_Courtyard%2C_Looking_West.jpg/960px-Louvre_Courtyard%2C_Looking_West.jpg', 'Benh LIEU SONG (Flickr), CC BY-SA 4.0', 3),
  ('chambord', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/22/Chambord_Castle.jpg/960px-Chambord_Castle.jpg', 'Martin Falbisoner, CC BY-SA 3.0', 1),
  ('chambord', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/29/Ch%C3%A2teau_de_Chambord%2C_Southeast_view_20170610_1.jpg/960px-Ch%C3%A2teau_de_Chambord%2C_Southeast_view_20170610_1.jpg', 'DXR, CC BY-SA 4.0', 2),
  ('chambord', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e3/South-West_facade_of_the_Castle_of_Chambord_02.jpg/960px-South-West_facade_of_the_Castle_of_Chambord_02.jpg', 'Krzysztof Golik, CC BY-SA 4.0', 3),
  ('riviera', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/51/Cannes_C%C3%B4te_D_%27_Azur_Lake_Promenade_Palm_Trees.jpg/960px-Cannes_C%C3%B4te_D_%27_Azur_Lake_Promenade_Palm_Trees.jpg', 'hpgruesen, CC0', 1),
  ('riviera', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/03/Sunrise_C%C3%B4te_D_Azur_%28179033469%29.jpeg/960px-Sunrise_C%C3%B4te_D_Azur_%28179033469%29.jpeg', 'Robin Stumm, CC BY 3.0', 2),
  ('riviera', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Backlit_view_of_the_complete_French_Riviera.jpg/960px-Backlit_view_of_the_complete_French_Riviera.jpg', 'Olivier Cleynen, CC BY 4.0', 3),
  ('mont-saint-michel', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c5/MSM_sunset_02.JPG/960px-MSM_sunset_02.JPG', 'Benh LIEU SONG, CC BY 2.5', 1),
  ('mont-saint-michel', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9d/Mont_st_michel_vue_baie_tombelaine.jpg/960px-Mont_st_michel_vue_baie_tombelaine.jpg', 'Velvet, CC BY-SA 4.0', 2),
  ('mont-saint-michel', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0d/Mont_St_Michel_at_sunrise.jpg/960px-Mont_St_Michel_at_sunrise.jpg', 'Lynx1211, CC BY-SA 4.0', 3),
  ('kyoto', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/83/Kiyomizu-dera%2C_Kyoto%2C_November_2016_-01.jpg/960px-Kiyomizu-dera%2C_Kyoto%2C_November_2016_-01.jpg', 'Martin Falbisoner, CC BY-SA 4.0', 1),
  ('kyoto', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/de/Water_reflection_of_Kinkaku-ji_Temple_a_sunny_day%2C_Kyoto%2C_Japan.jpg/960px-Water_reflection_of_Kinkaku-ji_Temple_a_sunny_day%2C_Kyoto%2C_Japan.jpg', 'Basile Morin, CC BY-SA 4.0', 2),
  ('kyoto', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0e/Torii_path_with_lantern_at_Fushimi_Inari_Taisha_Shrine%2C_Kyoto%2C_Japan.jpg/960px-Torii_path_with_lantern_at_Fushimi_Inari_Taisha_Shrine%2C_Kyoto%2C_Japan.jpg', 'Basile Morin, CC BY-SA 4.0', 3),
  ('santorini', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/58/Chapel_in_Akrotiri_-_Santorini_-_Greece_-_02.jpg/960px-Chapel_in_Akrotiri_-_Santorini_-_Greece_-_02.jpg', 'Norbert Nagel, CC BY-SA 3.0', 1),
  ('santorini', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d7/Crater_rim_-_Fira_-_Santorini_-_Greece_-_10.jpg/960px-Crater_rim_-_Fira_-_Santorini_-_Greece_-_10.jpg', 'Norbert Nagel, CC BY-SA 3.0', 2),
  ('santorini', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e7/Palea_Kameni_-_Santorini_-_Greece_-_11.jpg/960px-Palea_Kameni_-_Santorini_-_Greece_-_11.jpg', 'Norbert Nagel, CC BY-SA 3.0', 3),
  ('maldives', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/14/Maldives_Islands_-_Flickr_-_nattu.jpg/960px-Maldives_Islands_-_Flickr_-_nattu.jpg', 'Nattu from Male'', Maldives, CC BY 2.0', 1),
  ('maldives', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/62/Maldives_-_aerial_view1.jpg/960px-Maldives_-_aerial_view1.jpg', 'Hotel Kaesong, CC BY-SA 2.0', 2),
  ('maldives', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e6/Maldives_-_June_2017.jpg/960px-Maldives_-_June_2017.jpg', 'Hotel Kaesong, CC BY-SA 2.0', 3),
  ('machu-picchu', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b0/Machu_picchu_grande.jpg/960px-Machu_picchu_grande.jpg', 'Thomas Quine, CC BY 2.0', 1),
  ('machu-picchu', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/08/Machu_Picchu%2C_Per%C3%BA%2C_2015-07-30%2C_DD_40.JPG/960px-Machu_Picchu%2C_Per%C3%BA%2C_2015-07-30%2C_DD_40.JPG', 'Diego Delso, CC BY-SA 4.0', 2),
  ('machu-picchu', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6c/Machu_Picchu%2C_Per%C3%BA%2C_2015-07-30%2C_DD_41.JPG/960px-Machu_Picchu%2C_Per%C3%BA%2C_2015-07-30%2C_DD_41.JPG', 'Diego Delso, CC BY-SA 4.0', 3),
  ('cappadocia', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/78/View_of_Cappadocia_edit.jpg/960px-View_of_Cappadocia_edit.jpg', 'Brocken Inaglory Edit by CillanXC, CC BY-SA 3.0', 1),
  ('cappadocia', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/89/Cappadocia_Balloon_Inflating_Wikimedia_Commons.JPG/960px-Cappadocia_Balloon_Inflating_Wikimedia_Commons.JPG', 'Benh LIEU SONG (Flickr), CC BY-SA 3.0', 2),
  ('cappadocia', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ae/Cappadocia_Chimneys_Wikimedia_Commons.jpg/960px-Cappadocia_Chimneys_Wikimedia_Commons.jpg', 'Benh LIEU SONG, CC BY-SA 3.0', 3)
) as v(destination_id, url, credit, sort_order)
where exists (select 1 from public.destinations d where d.id = v.destination_id)
on conflict (destination_id, url) do nothing;

-- Mykonos: its cover was a map of the municipality, not a picture. Hide that
-- one and add real photos (Wikimedia Commons, free licences). Skipped if you
-- have no 'mykonos' destination.
update public.destination_images
   set is_visible = false
 where destination_id = 'mykonos'
   and url like '%2011_Dimos_Mykonou%';

insert into public.destination_images (destination_id, url, credit, sort_order)
select v.destination_id, v.url, v.credit, v.sort_order
from (values
  ('mykonos', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2d/Windmills_of_Mykonos.jpg/960px-Windmills_of_Mykonos.jpg', 'Julian Lupyan, CC0', 0),
  ('mykonos', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8a/Windmills_in_Mykonos_02.jpg/960px-Windmills_in_Mykonos_02.jpg', 'Bernard Gagnon, CC BY-SA 3.0', 1)
) as v(destination_id, url, credit, sort_order)
where exists (select 1 from public.destinations d where d.id = v.destination_id)
on conflict (destination_id, url) do nothing;

-- Who can read and write -----------------------------------------------------

alter table public.destination_images enable row level security;

drop policy if exists "Destination images are public"
  on public.destination_images;
create policy "Destination images are public"
  on public.destination_images for select using (true);

grant select on public.destination_images to anon, authenticated;

-- Destination cards and search -------------------------------------------------
-- With many destinations the app should not download every photo, review,
-- listing and offer to work a few things out. The database does it here and
-- sends back one page at a time. Run this file after reviews.sql, listings.sql
-- and offers.sql.

-- Both depend on each other's shape, so they are made again from scratch.
drop function if exists public.search_destinations;
drop view if exists public.destination_cards;

-- One row per destination with everything a card or its page shows: the names
-- it points to, the rating, the "from" price, the best offer and the photos.
-- "security_invoker" keeps the row level security of the tables underneath.
create view public.destination_cards
with (security_invoker = true)
as
select
  d.id,
  d.name,
  d.lat,
  d.lng,
  d.description,
  d.best_time,
  d.time_zone,
  d.tip,
  coalesce(ci.name, '') as city,
  coalesce(co.name, '') as country,
  coalesce(cat.name, '') as category,
  coalesce(cur.name || ' (' || cur.code || ')', '') as currency,
  coalesce(
    (select string_agg(l.name, ', ' order by cl.sort_order, l.name)
       from public.country_languages cl
       join public.languages l on l.id = cl.language_id
      where cl.country_id = d.country_id),
    '') as language,
  coalesce(rv.rating, 0) as rating,
  coalesce(rv.reviews, 0) as reviews,
  coalesce(stay.price, 0) as price,
  coalesce(stay.discount, 0) as discount,
  coalesce(stay.price_after_offer, 0) as price_after_offer,
  coalesce(photo.photos -> 0 ->> 'url', '') as image_url,
  coalesce(photo.photos, '[]'::jsonb) as photos
from public.destinations d
left join public.cities ci on ci.id = d.city_id
left join public.countries co on co.id = d.country_id
left join public.categories cat on cat.id = d.category_id
left join public.currencies cur on cur.code = co.currency_code
left join lateral (
  select round(avg(r.rating), 1)::double precision as rating,
         count(*)::integer as reviews
    from public.reviews r
   where r.destination_id = d.id
) rv on true
-- Hotels only: the cheapest one, the best offer running today among them, and
-- the cheapest after its own offer. Offers never add up.
left join lateral (
  select min(h.price) as price,
         max(h.percent) as discount,
         min(h.price * (100 - h.percent) / 100.0)::double precision
           as price_after_offer
    from (
      select li.price,
             coalesce((
               select max(o.percent)
                 from public.offers o
                where o.is_active
                  and (o.starts_on is null or o.starts_on <= current_date)
                  and (o.ends_on is null or o.ends_on >= current_date)
                  and (o.kind is null or o.kind = li.kind)
                  and (o.scope = 'all'
                    or (o.scope = 'country' and o.country_id = d.country_id)
                    or (o.scope = 'destination' and o.destination_id = d.id))
             ), 0) as percent
        from public.listings li
       where li.destination_id = d.id
         and li.kind = 'hotel'
         and li.is_visible
    ) h
) stay on true
left join lateral (
  select jsonb_agg(
           jsonb_build_object('url', i.url, 'credit', i.credit)
           order by i.sort_order, i.id) as photos
    from public.destination_images i
   where i.destination_id = d.id
     and i.is_visible
) photo on true;

grant select on public.destination_cards to anon, authenticated;

-- Kilometres between two points on the globe (the haversine formula).
create or replace function public.distance_km(
  lat1 double precision, lng1 double precision,
  lat2 double precision, lng2 double precision)
returns double precision
language sql
immutable
set search_path = ''
as $$
  select 2 * 6371 * asin(least(1, sqrt(
    power(sin(radians(lat2 - lat1) / 2), 2)
    + cos(radians(lat1)) * cos(radians(lat2))
      * power(sin(radians(lng2 - lng1) / 2), 2))))
$$;

-- One page of destinations, filtered and sorted. Every argument can be left
-- out.
--   q, category_name, max_price   what the search screen filters by
--   sort        'popularity', 'rating', 'price', 'distance' or 'recommended'
--   from_lat, from_lng            where the user is
--   viewed      ids of destinations looked at, most recent first
--   south, west, north, east      only places inside this part of the map
--   only_reviewed                 only places somebody has reviewed
create function public.search_destinations(
  q text default '',
  category_name text default 'All',
  max_price double precision default null,
  sort text default 'popularity',
  from_lat double precision default null,
  from_lng double precision default null,
  viewed text[] default '{}',
  south double precision default null,
  west double precision default null,
  north double precision default null,
  east double precision default null,
  only_reviewed boolean default false,
  page_size integer default 20,
  page_offset integer default 0)
returns setof public.destination_cards
language sql
stable
set search_path = ''
as $$
  -- The places looked at, newest first.
  with seen as (
    select d.id, d.lat, d.lng, v.ord - 1 as position
      from unnest(viewed[1:20]) with ordinality as v(id, ord)
      join public.destinations d on d.id = v.id
  ),
  -- The three closest places to each of them.
  neighbours as (
    select s.id as seen_id, n.id
      from seen s
      cross join lateral (
        select d.id
          from public.destinations d
         where d.id <> s.id
           and public.distance_km(s.lat, s.lng, d.lat, d.lng) <= 3000
         order by public.distance_km(s.lat, s.lng, d.lat, d.lng)
         limit 3
      ) n
     where sort = 'recommended'
  )
  select c.*
    from public.destination_cards c
   where (trim(q) = '' or position(lower(trim(q)) in lower(
           concat_ws(' ', c.name, c.city, c.country, c.category))) > 0)
     and (category_name = 'All' or c.category = category_name)
     -- A budget needs a price: a place with no hotel is left out.
     and (max_price is null or (c.price > 0 and
          coalesce(nullif(c.price_after_offer, 0), c.price) <= max_price))
     and (not only_reviewed or c.reviews > 0)
     and (south is null or c.lat between south and north)
     -- A map view across the date line has its west edge east of its east edge.
     and (west is null
          or (west <= east and c.lng between west and east)
          or (west > east and (c.lng >= west or c.lng <= east)))
   order by
     case when sort = 'popularity' then c.reviews end desc,
     case when sort = 'rating' then c.rating end desc,
     case when sort = 'price' then
       coalesce(nullif(c.price_after_offer, 0), nullif(c.price, 0)::double precision, 1e9)
     end,
     case when sort = 'distance' then
       public.distance_km(from_lat, from_lng, c.lat, c.lng)
     end,
     -- A mix of what was looked at (0.4), the rating (0.3) and how near it is
     -- (0.3). A rating with few reviews starts from 3.5.
     case when sort = 'recommended' then
       0.4 * coalesce((
         select max(
             1 / (1 + 0.35 * s.position)
             * case
                 when s.id = c.id then 1
                 else greatest(
                   exp(-public.distance_km(s.lat, s.lng, c.lat, c.lng) / 3000),
                   case when exists (
                     select 1 from neighbours n
                      where n.seen_id = s.id and n.id = c.id) then 0.8 else 0 end)
               end)
           from seen s), 0)
       + 0.3 * (c.rating * c.reviews + 3.5 * 2) / (c.reviews + 2) / 5
       + 0.3 * coalesce(
           exp(-public.distance_km(from_lat, from_lng, c.lat, c.lng) / 3000), 0)
     end desc,
     c.reviews desc,
     c.name,
     c.id
   limit least(greatest(page_size, 1), 200)
  offset greatest(page_offset, 0)
$$;

grant execute on function public.search_destinations to anon, authenticated;
