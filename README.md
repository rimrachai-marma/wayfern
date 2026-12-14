# Wayfern

[![CI](https://github.com/rimrachai-marma/wayfern/actions/workflows/ci.yml/badge.svg)](https://github.com/rimrachai-marma/wayfern/actions/workflows/ci.yml)

*Find your next horizon.* A travel app for discovering and booking destinations,
built with Flutter to learn and practise its ecosystem. It runs on Android and
in the browser. It starts in demo mode with no setup, and can use
[Supabase](https://supabase.com) for accounts, a community feed and private
messages.

## Screenshots

<p align="center">
  <img src="docs/screenshots/home.jpg" width="30%" alt="Home">
  <img src="docs/screenshots/explore.jpg" width="30%" alt="Explore">
  <img src="docs/screenshots/map.jpg" width="30%" alt="Map">
</p>
<p align="center">
  <img src="docs/screenshots/details.jpg" width="30%" alt="Destination details">
  <img src="docs/screenshots/community.jpg" width="30%" alt="Community feed">
  <img src="docs/screenshots/profile.jpg" width="30%" alt="Profile">
</p>

These come from demo mode, so every name and photo is sample data.

## Features

- Splash screen, onboarding, login, registration and guest mode
- Home screen with Nearby Destinations, Recommended Places and Traveler Favorites
- Nearby results based on your device location, or a city you search for
- Explore, and search with filters and history
- Map with destination markers (OpenStreetMap, no API key needed)
- Destination details
- Demo booking with a price breakdown (try the coupon `WAYFERN10`), booking
  history and cancellation
- Wishlist, notifications and profile
- Light and dark themes, following the device or your choice in Settings
- Current weather and a 5-day forecast for each destination, from [Open-Meteo](https://open-meteo.com) (free for non-commercial use)
- Reviews for each destination: read sample reviews and write, edit or delete your own (saved on the device)
- Hotels, activities, multi-day travel packages and transport on each destination page, with demo booking
- Optional fingerprint lock (Settings > Privacy), checked with `local_auth`
- "Continue with Google" through Supabase (setup steps in
  [`docs/google-login.md`](docs/google-login.md))
- Push notifications for private messages and comments on your posts, on
  Android (setup steps in
  [`docs/push-notifications.md`](docs/push-notifications.md))
- Report button on community posts, and private one-to-one messages that
  arrive live, with photos that only the two people can open (start one from
  a post's menu, read them in Profile > Messages)
- Community feed with photos, likes and comments
- Live chat room for each destination
- Trip planner: create and edit trips, and arrange destinations day by day (saved on the device)

Bookings are a demo: no payment is taken. Destinations, ratings and prices are
sample data.

## Getting started

You need Flutter 3.50.3 or newer (Dart 3.14.3 or newer).

```bash
git clone https://github.com/rimrachai-marma/wayfern.git
cd wayfern
flutter pub get
flutter run -d chrome
```

### Android

Install Android Studio (it brings the Android SDK), then start an emulator or
plug in a phone with USB debugging on, and run `flutter run`.

To build an installable APK:

```bash
flutter build apk --release
```

Add `--dart-define-from-file=supabase.env.json` to the command (see
[Connect Supabase](#connect-supabase-optional)) to build with your backend. The
file appears at `build/app/outputs/flutter-apk/app-release.apk`. Android builds
have been tried on a real phone. iOS has not been tested.

## Connect Supabase (optional)

Without Supabase the app runs in demo mode: it uses built-in sample data, and any
valid email can log in.

1. Create a project at [supabase.com](https://supabase.com).
2. Run [`supabase/schema.sql`](supabase/schema.sql) in its SQL Editor. It creates
   the destinations table and fills it with the sample destinations.
3. Create `supabase.env.json` in the project root with your project URL and
   publishable (anon) key. Git ignores this file.

```json
{
  "SUPABASE_URL": "YOUR_URL",
  "SUPABASE_ANON_KEY": "YOUR_KEY"
}
```

4. Run [`supabase/community.sql`](supabase/community.sql) for the community feed
   and [`supabase/chat.sql`](supabase/chat.sql) for the live chat rooms. Run [`supabase/reports.sql`](supabase/reports.sql) to
   let people report community posts, and [`supabase/community_threads.sql`](supabase/community_threads.sql)
   for up to 6 photos on a post and nested replies to comments (redeploy the
   `push-message` function so a reply alerts the person being answered); read the reports in the dashboard under
   Table Editor > `post_reports`. Run [`supabase/messages.sql`](supabase/messages.sql)
   for private one-to-one messages, then
   [`supabase/message_photos.sql`](supabase/message_photos.sql) to let them
   carry photos (kept in a private storage bucket). Run
   [`supabase/live_chat.sql`](supabase/live_chat.sql) for online status, the
   typing indicator and delivery ticks, then
   [`supabase/seen.sql`](supabase/seen.sql) for "Seen". Run
   [`supabase/push.sql`](supabase/push.sql) too if you want phone alerts (see
   [`docs/push-notifications.md`](docs/push-notifications.md)).
   Also run [`supabase/bookings.sql`](supabase/bookings.sql),
   [`supabase/trips.sql`](supabase/trips.sql),
   [`supabase/reviews.sql`](supabase/reviews.sql) and
   [`supabase/favorites.sql`](supabase/favorites.sql) in the SQL Editor too, for
   bookings, trips, shared reviews and favorites. Run
   [`supabase/listings.sql`](supabase/listings.sql) for the hotels, activities,
   packages and rides shown on each destination, with their prices and room
   sizes (add and edit them in the dashboard; a destination's "From" price is
   its cheapest hotel), then [`supabase/offers.sql`](supabase/offers.sql) for
   sales: one offer can cover every place, one country or one destination, with
   start and end dates, and the biggest running offer wins. Run
   [`supabase/destination_images.sql`](supabase/destination_images.sql) for the
   photos of each destination: the first photo is the cover, all of them show
   in a swipeable slider (add and reorder them in `destination_images`). Run [`supabase/countries.sql`](supabase/countries.sql) last (see
   [Countries, cities and ratings](#countries-cities-and-ratings)).
5. Start the app with it:

```bash
flutter run -d chrome --dart-define-from-file=supabase.env.json
```

Supabase then handles login, registration, password reset and the destination
list, keeps each user's bookings, trips and favorites, and shares reviews between
users. Whatever a guest saves stays only on the device. There is no way to report
a review; remove unwanted ones in the Supabase dashboard.

### Countries, cities and ratings

[`supabase/countries.sql`](supabase/countries.sql) adds `countries`, `cities`,
`currencies` and `languages` as tables of their own, filled from your existing
destinations. Each currency and language is stored once and shared by every
country that uses it. A country name is unique, and a city name is unique inside
its country. Edit them in the Table Editor (or from an admin app):

- **Explore** shows the countries that are visible in the `countries` table, in
  `sort_order`, each with its `image_url`. A country with no destination yet is
  left out. Without the table, the list comes from the destinations.
- Pick a `city_id` on a destination and its city, country, currency and
  languages are filled in for you.
- **Ratings** are never typed in. The app works each destination's average and
  review count out from the `reviews` table, so they change the moment someone
  writes or deletes a review. A destination nobody reviewed shows "New". The old
  `rating` and `reviews` columns of `destinations` are ignored; once every phone
  has the new app, run [`supabase/cleanup_destinations.sql`](supabase/cleanup_destinations.sql)
  to remove them. It also removes the copied `city`, `country`, `category`,
  `currency` and `language` text: the app reads those through the links.

## Learning: connect with a REST API

The code includes a commented-out example that loads destinations with plain HTTP
requests (GET and POST, headers, JSON, status codes). Start with
[`destination_api_service.dart`](lib/data/services/destination_api_service.dart),
which explains how to switch it on.

## Architecture

The app follows the Flutter team's
[app architecture guide](https://docs.flutter.dev/app-architecture): MVVM with
separate UI and data layers. State management and dependency injection use
[Riverpod](https://riverpod.dev): repositories and view models are `Notifier`s.

```
lib/
  main.dart            Entry point
  app.dart             MaterialApp and router
  config/              Dependency injection, build settings
  routing/             go_router routes and redirects
  domain/
    models/            Immutable data types
    use_cases/         Logic shared by several view models
  data/
    repositories/      An abstract class and its implementations, one folder each
    services/          Wrappers for storage, location, geocoding and Supabase
  ui/
    core/              Theme, shared widgets, shared view models
    <feature>/
      view_models/     State and logic for the screen
      widgets/         The screen and its parts
  utils/               Result, validators, formatters
test/                  Tests
testing/fakes/         Test doubles
```

When adding a feature:

- Widgets only display state and pass user actions to their view model.
- View models talk to repositories, never to services directly.
- Repositories are the single source of truth for their data.
- Add the route in `lib/routing/router.dart` and any new repository provider in
  `lib/data/repositories/repository_providers.dart`.

## Built with

| Package | Used for |
|---|---|
| `material_ui` | Material widgets |
| `flutter_riverpod` | State management and dependency injection |
| `go_router` | Navigation |
| `flutter_map`, `latlong2` | Maps and distances |
| `geolocator` | Device location |
| `http` | Place name lookup and city search |
| `shared_preferences` | On-device storage |
| `supabase_flutter` | Optional backend: login, database, realtime, storage |
| `firebase_core`, `firebase_messaging` | Push notifications on Android |
| `local_auth` | Fingerprint lock |
| `image_picker` | Photos in posts and messages |
| `connectivity_plus` | Offline notice |
| `cached_network_image` | Photos that stay on the device once loaded |
| `google_fonts` | The Inter typeface |

## Tests

```bash
flutter analyze
flutter test
```

GitHub Actions runs both on every push (see the badge at the top).

## Not built yet

Real payments. Bookings stay a demo until a payment provider is connected.

## Before releasing

- **Place search:** city names come from OpenStreetMap's public
  [Nominatim](https://operations.osmfoundation.org/policies/nominatim/) server,
  which is for light use only. Switch to a paid or self-hosted geocoder. The
  device position is rounded to about 1 km before it is sent.
- **Map tiles:** the public OpenStreetMap tile server also has a
  [usage policy](https://operations.osmfoundation.org/policies/tiles/).
- **Photos:** sample photos load from Wikimedia Commons and Unsplash. Check each
  photo's license.
