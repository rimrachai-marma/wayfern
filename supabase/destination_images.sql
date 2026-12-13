-- Run this in the Supabase dashboard: SQL Editor > New query.
--
-- Photos of a destination: as many as you like, in the order you choose. The
-- FIRST one (lowest sort_order) is the cover, shown on cards and at the top of
-- the destination page; they all appear in the page's photo slider.
--
-- Run it after schema.sql. It is safe to run again.
--
--   * The photo each destination already had becomes its first photo, so the
--     destinations.image_url column is no longer needed and is removed.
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

-- Move today's cover photos over, once, then drop the old column.
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'destinations'
      and column_name = 'image_url'
  ) then
    execute $q$
      insert into public.destination_images (destination_id, url, sort_order)
      select id, image_url, 0
      from public.destinations
      where image_url is not null and image_url <> ''
      on conflict (destination_id, url) do nothing
    $q$;
    alter table public.destinations drop column image_url;
  end if;
end $$;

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

-- Who can read and write -----------------------------------------------------

alter table public.destination_images enable row level security;

drop policy if exists "Destination images are public"
  on public.destination_images;
create policy "Destination images are public"
  on public.destination_images for select using (true);

grant select on public.destination_images to anon, authenticated;
