# Wayfern

[![CI](https://github.com/rimrachai-marma/wayfern/actions/workflows/ci.yml/badge.svg)](https://github.com/rimrachai-marma/wayfern/actions/workflows/ci.yml)

*Find your next horizon.* A travel app for discovering and booking destinations,
built with Flutter to learn and practise its ecosystem.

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

To run on Android, install Android Studio, start an emulator and use
`flutter run`. The Android and iOS builds have not been tested yet.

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
   let people report community posts; read the reports in the dashboard under
   Table Editor > `post_reports`. Run [`supabase/messages.sql`](supabase/messages.sql)
   for private one-to-one messages, then
   [`supabase/message_photos.sql`](supabase/message_photos.sql) to let them
   carry photos (kept in a private storage bucket).
   Also run [`supabase/bookings.sql`](supabase/bookings.sql),
   [`supabase/trips.sql`](supabase/trips.sql),
   [`supabase/reviews.sql`](supabase/reviews.sql) and
   [`supabase/favorites.sql`](supabase/favorites.sql) in the SQL Editor too, for
   bookings, trips, shared reviews and favorites.
5. Start the app with it:

```bash
flutter run -d chrome --dart-define-from-file=supabase.env.json
```

Supabase then handles login, registration, password reset and the destination
list, keeps each user's bookings, trips and favorites, and shares reviews between
users. Whatever a guest saves stays only on the device. There is no way to report
a review; remove unwanted ones in the Supabase dashboard.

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
| `supabase_flutter` | Optional backend |
| `google_fonts` | The Inter typeface |

## Tests

```bash
flutter analyze
flutter test
```

## Not built yet

Apple and phone login; real payments.

## Before releasing

- **Place search:** city names come from OpenStreetMap's public
  [Nominatim](https://operations.osmfoundation.org/policies/nominatim/) server,
  which is for light use only. Switch to a paid or self-hosted geocoder. The
  device position is rounded to about 1 km before it is sent.
- **Map tiles:** the public OpenStreetMap tile server also has a
  [usage policy](https://operations.osmfoundation.org/policies/tiles/).
- **Photos:** sample photos load from Wikimedia Commons and Unsplash. Check each
  photo's license.
