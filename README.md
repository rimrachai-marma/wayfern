# Wayfern

[![CI](https://github.com/rimrachai-marma/wayfern/actions/workflows/ci.yml/badge.svg)](https://github.com/rimrachai-marma/wayfern/actions/workflows/ci.yml)

*Find your next horizon.* A travel app for discovering and booking destinations,
built with Flutter to learn and practise its ecosystem. It runs on Android and
in the browser. It starts in demo mode with no setup, and can use
[Supabase](https://supabase.com) for accounts, a community feed, chat and
private messages.

**[Download the Android APK](https://github.com/rimrachai-marma/wayfern/releases/latest/download/wayfern.apk)**
(about 60 MB). Your phone will ask you to allow installing apps from outside the
Play Store. This build uses the project's own Supabase backend, so anything you
post there is stored online and seen by other users.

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

These come from demo mode, so every name and photo is sample data. Some screens,
such as the community feed and the map, have changed since they were taken.

## Features

**Discover**

- Home screen with Nearby Destinations, Recommended Places and Traveler Favorites
  (6 places each, asked of the database; "See all" loads 20 at a time as you
  scroll)
- Recommendations that weigh the places you viewed (and their neighbours),
  ratings and how far away each one is
- Your location from the device, or a city you search for. The app asks for one
  when it can't find you; it never assumes a place
- Explore, and search with filters and history
- Map with destination markers (the database sends the ones matching your
  search and category) and a dot for where you are (OpenStreetMap, no API key
  needed)
- Destination details with photos, weather and a 5-day forecast from
  [Open-Meteo](https://open-meteo.com) (free for non-commercial use), and reviews
- Tap a destination's map to open it in your phone's map app

**Plan and book**

- Hotels, activities, multi-day travel packages and transport on each
  destination page, with offers
- Demo booking with a price breakdown (try the coupon `WAYFERN10`), booking
  history and cancellation
- Trip planner: create and edit trips, and arrange destinations day by day
- Wishlist

**Community and chat**

- Community feed with up to 6 photos on a post (cropped square or portrait),
  likes, nested comment replies, a report button and editing your own post's
  text and photos; it loads 20 posts at a time, more as you scroll
- Destination chat rooms load 50 messages at a time, with "Load older messages"
- Search runs in the database, 20 places at a time, and uses the copy on the
  device without internet
- Private messages load the newest 200, with a button for older messages and
  older conversations
- Private one-to-one messages with photos that only the two people can open
  (start one from a post's menu, read them in Profile > Messages)
- Live chat room for each destination
- Online status and a typing indicator in messages and chat rooms
- Sent, delivered and "Seen" receipts on private messages
- Push notifications for private messages, comments on your posts and new
  offers, on Android (setup steps in
  [`docs/push-notifications.md`](docs/push-notifications.md))

**Account and settings**

- Splash screen, onboarding, login, registration and guest mode
- "Continue with Google" through Supabase (setup steps in
  [`docs/google-login.md`](docs/google-login.md))
- Notifications: a real list of new messages, comments on your posts and new
  offers, updating live, with unread dots and "mark all read"
- Plain-language error messages on the login and register screens
- Profile
- Light and dark themes, following the device or your choice in Settings
- Optional fingerprint lock (Settings > Privacy), checked with `local_auth`

With Supabase connected, guests can browse but need an account to post or chat.

Bookings are a demo: no payment is taken. Destinations and prices are sample
data.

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

To publish a new version, create a
[release](https://github.com/rimrachai-marma/wayfern/releases/new) with a new tag
and attach the file as `wayfern.apk`, so the download link above finds it. APKs
are not kept in the repository.

## Connect Supabase (optional)

Without Supabase the app runs in demo mode: it uses built-in sample data, and any
valid email can log in.

1. Create a project at [supabase.com](https://supabase.com).
2. Run [`supabase/schema.sql`](supabase/schema.sql) in its SQL Editor. It creates
   the destinations, countries, cities, categories, currencies and languages
   tables and fills them with samples.
3. Create `supabase.env.json` in the project root with your project URL and
   publishable (anon) key. Git ignores this file.

```json
{
  "SUPABASE_URL": "YOUR_URL",
  "SUPABASE_ANON_KEY": "YOUR_KEY"
}
```

4. Run [`supabase/community.sql`](supabase/community.sql) for the community feed
   (redeploy the `push-message` function so a reply alerts the person being
   answered) and [`supabase/chat.sql`](supabase/chat.sql) for the live chat
   rooms. Run [`supabase/reports.sql`](supabase/reports.sql) to let people report
   community posts; read the reports in the dashboard under Table Editor >
   `post_reports`. Run [`supabase/messages.sql`](supabase/messages.sql) for
   private one-to-one messages with photos, then
   [`supabase/live_chat.sql`](supabase/live_chat.sql) for online status, the
   typing indicator, delivery ticks and "Seen". Run
   [`supabase/push.sql`](supabase/push.sql) too: it creates the in-app
   Notifications list, and the phone alerts use it (see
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
   [`supabase/destination_images.sql`](supabase/destination_images.sql) **last,
   after listings, offers and reviews**. The app needs it: it creates the
   `destination_cards` view, which gives every destination its rating, review
   count, "From" price, offer and photos, plus the `search_destinations`
   function that Home, Map, Explore and Search use. It also holds the photos of
   each destination: the first photo is the cover, all of them show in a
   swipeable slider (add and reorder them in `destination_images`). Run it
   again whenever the file changes; it is safe to repeat.
   See [Countries, cities and ratings](#countries-cities-and-ratings) for
   editing places.
5. Start the app with it:

```bash
flutter run -d chrome --dart-define-from-file=supabase.env.json
```

Supabase then handles login, registration, password reset and the destination
list, keeps each user's bookings, trips and favorites, and shares reviews between
users. Whatever a guest saves stays only on the device. There is no way to report
a review; remove unwanted ones in the Supabase dashboard.

### Countries, cities and ratings

[`supabase/schema.sql`](supabase/schema.sql) keeps `countries`, `cities`,
`categories`, `currencies` and `languages` as tables of their own, so each one
is stored once and shared. A country name is unique, and a city name is unique
inside its country. Edit them in the Table Editor (or from an admin app):

- **Explore** shows the countries that are visible in the `countries` table, in
  `sort_order`, each with its `image_url`. A country with no destination yet is
  left out.
- Pick a `city_id` and a `category_id` on a destination. Its country is filled
  in from the city, and the currency and languages come from the country.
- **Ratings** are never typed in. The database works each destination's average
  and review count out from the `reviews` table (the `destination_cards` view),
  and the app fetches that place again after you write or delete a review. A
  destination nobody reviewed shows "New".
- The app downloads no places at startup. It reads its saved copy, then fetches
  what a screen needs (a page of results, or one place opened by link). Explore's
  country row, the Search price slider and the trip planner fetch every place
  once when opened.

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
| `url_launcher` | Opening a place in the device's map app |
| `image` | Cropping and resizing post photos |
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
