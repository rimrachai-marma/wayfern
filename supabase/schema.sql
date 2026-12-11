-- Run this in the Supabase dashboard: SQL Editor > New query.
-- While the table is empty the app shows its built-in sample destinations.

create table if not exists public.destinations (
  id          text primary key,
  name        text not null,
  city        text not null,
  country     text not null,
  category    text not null,
  rating      numeric(2,1) not null check (rating between 0 and 5),
  reviews     integer not null default 0,
  price       integer not null check (price >= 0),
  discount    integer not null default 0 check (discount between 0 and 100),
  image_url   text not null,
  lat         double precision not null,
  lng         double precision not null,
  description text not null,
  best_time   text not null,
  currency    text not null,
  language    text not null,
  time_zone   text not null,
  tip         text not null
);

-- Anyone may read destinations; only the dashboard can change them.
alter table public.destinations enable row level security;

drop policy if exists "Destinations are public" on public.destinations;
create policy "Destinations are public"
  on public.destinations for select
  using (true);

-- One example row. Add more from the Table Editor.
insert into public.destinations values (
  'eiffel', 'Eiffel Tower', 'Paris', 'France', 'City', 4.7, 2800, 160, 20,
  'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/85/Tour_Eiffel_Wikimedia_Commons_%28cropped%29.jpg/960px-Tour_Eiffel_Wikimedia_Commons_%28cropped%29.jpg',
  48.8584, 2.2945,
  'The iron landmark of Paris, with wide views over the Seine.',
  'Apr to Jun', 'Euro (EUR)', 'French', 'UTC+1',
  'Book a timed ticket to skip the longest queue.'
) on conflict (id) do nothing;
