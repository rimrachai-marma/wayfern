-- Run this in the Supabase dashboard: SQL Editor > New query.
--
-- Hotels, activities, packages and rides to book at a destination. Until now
-- they were made-up samples inside the app. Run it after schema.sql. It is
-- safe to run again: it never overwrites a row you have edited.
--
-- Add, edit and hide listings in the dashboard (or from an admin app that uses
-- the service role on a server, never inside a phone app).
--
-- Prices live here. A destination shows "From $X": its cheapest hotel. Offers
-- (a percentage off) are not set here but in the offers table, see offers.sql.
--
-- Star ratings are not stored: there are no reviews for listings yet, so the
-- app shows the description instead of a made-up number.

-- 1. The table ------------------------------------------------------------------

create table if not exists public.listings (
  id             text primary key,
  destination_id text not null
                 references public.destinations (id) on delete cascade,
  kind           text not null
                 check (kind in ('hotel', 'activity', 'package', 'transport')),
  name           text not null,
  -- Dollars: per room per night for a hotel, per person for an activity or a
  -- ride, per person for the whole trip for a package.
  price          integer not null check (price >= 0),
  description    text not null default '',
  -- Packages only: how many days, and what happens on each one.
  days           integer not null default 1 check (days >= 1),
  itinerary      text[] not null default '{}',
  -- Rides only.
  mode           text check (mode in ('flight', 'train', 'bus', 'ferry')),
  -- Smaller numbers come first inside a destination.
  sort_order     integer not null default 0,
  is_visible     boolean not null default true
);

create index if not exists listings_destination_idx
  on public.listings (destination_id, kind);

-- Guests per room: the most guests one room takes. When a booking has more
-- guests than the rooms hold, the app adds rooms. Set it on each hotel, since
-- every room type has its own limit (the default is 2).
alter table public.listings
  add column if not exists max_guests_per_room integer not null default 2
  check (max_guests_per_room >= 1);

-- An earlier copy of this file also added the column to destinations. It is not
-- used, so it is removed.
alter table public.destinations drop column if exists max_guests_per_room;

-- 2. Starting rows: what the app showed before ------------------------------------

insert into public.listings
  (id, destination_id, kind, name, price, description, days, itinerary, mode,
   sort_order)
select v.id, v.destination_id, v.kind, v.name, v.price, v.description,
       v.days, v.itinerary::text[], v.mode, v.sort_order
from (values
('phuket-package-0', 'phuket', 'package', 'Phuket Island Escape', 420, 'Beaches, boats and the old town.', 4, array['Arrive and settle in by the beach', 'Island hopping by boat', 'Old town walk and night market', 'Free morning, then departure'], null, 0),
('bali-package-0', 'bali', 'package', 'Bali Culture and Coast', 520, 'Temples, rice terraces and surf.', 5, array['Arrive in Ubud', 'Rice terrace walk and cooking class', 'Temple visits and a dance show', 'Move to the coast', 'Beach morning, then departure'], null, 0),
('eiffel-package-0', 'eiffel', 'package', 'Paris Highlights', 380, 'The big sights with time to wander.', 3, array['Arrive and walk along the Seine', 'Eiffel Tower and an evening river cruise', 'Montmartre, then departure'], null, 0),
('louvre-package-0', 'louvre', 'package', 'Paris Art Weekend', 340, 'Museums and quiet cafes.', 3, array['Arrive and explore the Marais', 'Guided Louvre highlights', 'Orsay Museum, then departure'], null, 0),
('chambord-package-0', 'chambord', 'package', 'Loire Castles Tour', 360, 'Three castles by car and bike.', 3, array['Arrive and tour Chambord', 'Cycle to Cheverny and Blois', 'Vineyard tasting, then departure'], null, 0),
('riviera-package-0', 'riviera', 'package', 'Riviera Coast Break', 560, 'Sea views from Nice to Monaco.', 4, array['Arrive in Nice', 'Old town and the seafront', 'Coastal train to Monaco', 'Sailing trip, then departure'], null, 0),
('mont-saint-michel-package-0', 'mont-saint-michel', 'package', 'Normandy Abbey Trip', 210, 'The abbey at low and high tide.', 2, array['Arrive and walk the bay at low tide', 'Abbey tour at dawn, then departure'], null, 0),
('cappadocia-package-0', 'cappadocia', 'package', 'Cappadocia Balloon Break', 450, 'Cave hotels and a sunrise flight.', 3, array['Arrive and settle into a cave hotel', 'Sunrise balloon flight and valley hike', 'Underground city, then departure'], null, 0),
('kyoto-package-0', 'kyoto', 'package', 'Kyoto Temples and Tea', 600, 'Quiet temples and a tea ceremony.', 4, array['Arrive and stroll through Gion', 'Early temple walk', 'Tea ceremony and Arashiyama', 'Free morning, then departure'], null, 0),
('santorini-package-0', 'santorini', 'package', 'Santorini Sunset Stay', 640, 'Caldera views and slow evenings.', 4, array['Arrive and watch the sunset in Oia', 'Sunset catamaran cruise', 'Volcano and hot springs', 'Free morning, then departure'], null, 0),
('maldives-package-0', 'maldives', 'package', 'Maldives Reef Retreat', 1100, 'Lagoons, snorkelling and rest.', 5, array['Seaplane transfer and arrival', 'Reef snorkelling', 'Dolphin cruise', 'Free day by the water', 'Departure'], null, 0),
('machu-picchu-package-0', 'machu-picchu', 'package', 'Machu Picchu Express', 780, 'From Cusco to the citadel.', 4, array['Arrive in Cusco and rest for the altitude', 'Sacred Valley tour', 'Train and guided Machu Picchu visit', 'Return to Cusco, then departure'], null, 0),
('phuket-transport-0', 'phuket', 'transport', 'Direct flight to Phuket', 140, 'Departs 08:30, about 2 h 40 min.', 1, '{}', 'flight', 0),
('phuket-transport-1', 'phuket', 'transport', 'Overnight bus from Bangkok', 35, 'Departs 19:00, about 12 h.', 1, '{}', 'bus', 1),
('bali-transport-0', 'bali', 'transport', 'Direct flight to Denpasar', 160, 'Departs 10:15, about 3 h 30 min.', 1, '{}', 'flight', 0),
('bali-transport-1', 'bali', 'transport', 'Fast boat from Lombok', 40, 'Departs 09:00, about 2 h.', 1, '{}', 'ferry', 1),
('eiffel-transport-0', 'eiffel', 'transport', 'High-speed train to Paris', 85, 'Departs 07:15, about 2 h 20 min.', 1, '{}', 'train', 0),
('eiffel-transport-1', 'eiffel', 'transport', 'Flight to Paris', 120, 'Departs 11:40, about 1 h 30 min.', 1, '{}', 'flight', 1),
('louvre-transport-0', 'louvre', 'transport', 'Regional train to Paris', 40, 'Departs 08:05, about 3 h.', 1, '{}', 'train', 0),
('louvre-transport-1', 'louvre', 'transport', 'Coach to Paris', 25, 'Departs 06:30, about 5 h.', 1, '{}', 'bus', 1),
('chambord-transport-0', 'chambord', 'transport', 'Train to Blois, then shuttle', 55, 'Departs 09:10, about 2 h 15 min.', 1, '{}', 'train', 0),
('chambord-transport-1', 'chambord', 'transport', 'Coach from Paris', 30, 'Departs 08:00, about 3 h.', 1, '{}', 'bus', 1),
('riviera-transport-0', 'riviera', 'transport', 'High-speed train to Nice', 95, 'Departs 07:45, about 5 h 30 min.', 1, '{}', 'train', 0),
('riviera-transport-1', 'riviera', 'transport', 'Flight to Nice', 110, 'Departs 12:20, about 1 h 25 min.', 1, '{}', 'flight', 1),
('mont-saint-michel-transport-0', 'mont-saint-michel', 'transport', 'Train to Pontorson, then bus', 60, 'Departs 07:30, about 4 h.', 1, '{}', 'train', 0),
('mont-saint-michel-transport-1', 'mont-saint-michel', 'transport', 'Direct coach from Paris', 35, 'Departs 08:15, about 4 h 30 min.', 1, '{}', 'bus', 1),
('cappadocia-transport-0', 'cappadocia', 'transport', 'Flight to Kayseri', 90, 'Departs 09:50, about 1 h 20 min.', 1, '{}', 'flight', 0),
('cappadocia-transport-1', 'cappadocia', 'transport', 'Overnight bus from Istanbul', 30, 'Departs 20:00, about 10 h.', 1, '{}', 'bus', 1),
('kyoto-transport-0', 'kyoto', 'transport', 'Bullet train from Tokyo', 110, 'Departs 08:00, about 2 h 15 min.', 1, '{}', 'train', 0),
('kyoto-transport-1', 'kyoto', 'transport', 'Flight to Osaka, then train', 130, 'Departs 10:30, about 2 h.', 1, '{}', 'flight', 1),
('santorini-transport-0', 'santorini', 'transport', 'Direct flight to Santorini', 130, 'Departs 11:00, about 55 min.', 1, '{}', 'flight', 0),
('santorini-transport-1', 'santorini', 'transport', 'Ferry from Athens', 60, 'Departs 07:30, about 5 h.', 1, '{}', 'ferry', 1),
('maldives-transport-0', 'maldives', 'transport', 'Flight to Malé', 380, 'Departs 13:10, about 4 h.', 1, '{}', 'flight', 0),
('maldives-transport-1', 'maldives', 'transport', 'Speedboat to a local island', 45, 'Departs 15:00, about 1 h.', 1, '{}', 'ferry', 1),
('machu-picchu-transport-0', 'machu-picchu', 'transport', 'Scenic train from Cusco', 75, 'Departs 06:40, about 3 h 30 min.', 1, '{}', 'train', 0),
('machu-picchu-transport-1', 'machu-picchu', 'transport', 'Bus to Ollantaytambo', 20, 'Departs 06:00, about 2 h.', 1, '{}', 'bus', 1),
('phuket-hotel-0', 'phuket', 'hotel', 'Andaman Cove Resort', 120, 'Pool villas a short walk from sand.', 1, '{}', null, 0),
('phuket-hotel-1', 'phuket', 'hotel', 'Old Town House', 55, 'Small guesthouse in a restored shophouse.', 1, '{}', null, 1),
('phuket-activity-0', 'phuket', 'activity', 'Island hopping by boat', 45, 'A full day with snorkel stops.', 1, '{}', null, 0),
('phuket-activity-1', 'phuket', 'activity', 'Night market food tour', 25, 'Taste your way through the stalls.', 1, '{}', null, 1),
('bali-hotel-0', 'bali', 'hotel', 'Terrace View Villas', 95, 'Wake up above the rice fields.', 1, '{}', null, 0),
('bali-hotel-1', 'bali', 'hotel', 'Surf Lane Hostel', 28, 'Friendly rooms near the beach.', 1, '{}', null, 1),
('bali-activity-0', 'bali', 'activity', 'Sunrise volcano hike', 50, 'Start in the dark, breakfast on top.', 1, '{}', null, 0),
('bali-activity-1', 'bali', 'activity', 'Cooking class', 30, 'Shop at the market, then cook lunch.', 1, '{}', null, 1),
('eiffel-hotel-0', 'eiffel', 'hotel', 'Hotel Rive Claire', 190, 'Some rooms look out at the tower.', 1, '{}', null, 0),
('eiffel-hotel-1', 'eiffel', 'hotel', 'Marais Studio Rooms', 110, 'Compact and central.', 1, '{}', null, 1),
('eiffel-activity-0', 'eiffel', 'activity', 'Evening river cruise', 22, 'One hour on the Seine after dark.', 1, '{}', null, 0),
('eiffel-activity-1', 'eiffel', 'activity', 'Pastry workshop', 75, 'Make croissants with a baker.', 1, '{}', null, 1),
('louvre-hotel-0', 'louvre', 'hotel', 'Palais Garden Hotel', 210, 'Quiet courtyard by the museum.', 1, '{}', null, 0),
('louvre-hotel-1', 'louvre', 'hotel', 'Canal Side Inn', 98, 'Simple rooms, easy metro ride.', 1, '{}', null, 1),
('louvre-activity-0', 'louvre', 'activity', 'Guided highlights tour', 48, 'The famous works in two hours.', 1, '{}', null, 0),
('louvre-activity-1', 'louvre', 'activity', 'Sketching in the galleries', 35, 'A relaxed lesson with an artist.', 1, '{}', null, 1),
('chambord-hotel-0', 'chambord', 'hotel', 'Forest Gate Manor', 165, 'Country house at the edge of the park.', 1, '{}', null, 0),
('chambord-hotel-1', 'chambord', 'hotel', 'Loire Cottage Rooms', 82, 'Home-made breakfast included.', 1, '{}', null, 1),
('chambord-activity-0', 'chambord', 'activity', 'Bike the castle trail', 20, 'Flat paths through the woods.', 1, '{}', null, 0),
('chambord-activity-1', 'chambord', 'activity', 'Vineyard tasting', 40, 'Local wines with the grower.', 1, '{}', null, 1),
('riviera-hotel-0', 'riviera', 'hotel', 'Azure Promenade Hotel', 220, 'Sea-facing balconies.', 1, '{}', null, 0),
('riviera-hotel-1', 'riviera', 'hotel', 'Old Port Pension', 90, 'Cosy rooms above the harbour.', 1, '{}', null, 1),
('riviera-activity-0', 'riviera', 'activity', 'Coastal sailing trip', 85, 'Half a day with a swim stop.', 1, '{}', null, 0),
('riviera-activity-1', 'riviera', 'activity', 'Hill village walk', 30, 'Narrow lanes and wide views.', 1, '{}', null, 1),
('mont-saint-michel-hotel-0', 'mont-saint-michel', 'hotel', 'Tide Watch Inn', 140, 'See the abbey from your window.', 1, '{}', null, 0),
('mont-saint-michel-hotel-1', 'mont-saint-michel', 'hotel', 'Bay Farm Stay', 75, 'Quiet rooms a short drive away.', 1, '{}', null, 1),
('mont-saint-michel-activity-0', 'mont-saint-michel', 'activity', 'Guided bay walk', 18, 'Cross the sands at low tide.', 1, '{}', null, 0),
('mont-saint-michel-activity-1', 'mont-saint-michel', 'activity', 'Abbey tour', 25, 'Climb through centuries of building.', 1, '{}', null, 1),
('cappadocia-hotel-0', 'cappadocia', 'hotel', 'Cave Terrace Hotel', 130, 'Rooms carved into the rock.', 1, '{}', null, 0),
('cappadocia-hotel-1', 'cappadocia', 'hotel', 'Valley Pension', 48, 'Rooftop breakfast under the balloons.', 1, '{}', null, 1),
('cappadocia-activity-0', 'cappadocia', 'activity', 'Hot air balloon flight', 180, 'An hour in the air at sunrise.', 1, '{}', null, 0),
('cappadocia-activity-1', 'cappadocia', 'activity', 'Underground city tour', 35, 'Explore tunnels deep below ground.', 1, '{}', null, 1),
('kyoto-hotel-0', 'kyoto', 'hotel', 'Maple Lane Ryokan', 175, 'Tatami rooms and a shared bath.', 1, '{}', null, 0),
('kyoto-hotel-1', 'kyoto', 'hotel', 'Station Capsule Stay', 40, 'Clean, quiet and close to trains.', 1, '{}', null, 1),
('kyoto-activity-0', 'kyoto', 'activity', 'Tea ceremony', 32, 'Learn the steps in a wooden tea house.', 1, '{}', null, 0),
('kyoto-activity-1', 'kyoto', 'activity', 'Early temple walk', 28, 'Beat the crowds with a local guide.', 1, '{}', null, 1),
('santorini-hotel-0', 'santorini', 'hotel', 'Caldera White Suites', 260, 'Private terraces over the water.', 1, '{}', null, 0),
('santorini-hotel-1', 'santorini', 'hotel', 'Village Rooms Pyrgos', 85, 'Calmer, inland and good value.', 1, '{}', null, 1),
('santorini-activity-0', 'santorini', 'activity', 'Sunset catamaran', 95, 'Swim, eat on board, watch the sun set.', 1, '{}', null, 0),
('santorini-activity-1', 'santorini', 'activity', 'Volcano and hot springs', 40, 'A boat trip to the crater.', 1, '{}', null, 1),
('maldives-hotel-0', 'maldives', 'hotel', 'Lagoon Overwater Villas', 420, 'Steps lead straight into the sea.', 1, '{}', null, 0),
('maldives-hotel-1', 'maldives', 'hotel', 'Island Guesthouse', 110, 'A local island stay near the reef.', 1, '{}', null, 1),
('maldives-activity-0', 'maldives', 'activity', 'Reef snorkelling', 55, 'Swim with turtles if you are lucky.', 1, '{}', null, 0),
('maldives-activity-1', 'maldives', 'activity', 'Dolphin cruise', 65, 'Head out in the late afternoon.', 1, '{}', null, 1),
('machu-picchu-hotel-0', 'machu-picchu', 'hotel', 'Cloud Forest Lodge', 155, 'Surrounded by birds and orchids.', 1, '{}', null, 0),
('machu-picchu-hotel-1', 'machu-picchu', 'hotel', 'Riverside Hostel', 35, 'Basic rooms near the bus stop.', 1, '{}', null, 1),
('machu-picchu-activity-0', 'machu-picchu', 'activity', 'Guided ruins tour', 45, 'The story behind the stones.', 1, '{}', null, 0),
('machu-picchu-activity-1', 'machu-picchu', 'activity', 'Mountain viewpoint hike', 30, 'Steep, short and worth it.', 1, '{}', null, 1)
) as v(id, destination_id, kind, name, price, description, days, itinerary,
       mode, sort_order)
-- A destination you deleted is skipped instead of stopping the whole run.
where exists (select 1 from public.destinations d where d.id = v.destination_id)
on conflict (id) do nothing;

-- 3. Who can read and write ------------------------------------------------------

alter table public.listings enable row level security;

drop policy if exists "Listings are public" on public.listings;
create policy "Listings are public"
  on public.listings for select using (true);

grant select on public.listings to anon, authenticated;
