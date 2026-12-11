# Wayfern

*Find your next horizon.* A travel app built with Flutter to practise the ecosystem.

## Run it

```powershell
flutter pub get
```

```powershell
flutter run -d chrome
```

For Android, install Android Studio, start an emulator and use `flutter run`.

## Connect Supabase (optional)

Without it the app runs in demo mode: sample data, and any valid email can log in.

1. Create a project at supabase.com.
2. Run `supabase/schema.sql` in its SQL Editor.
3. Start the app with your project URL and anon key:

```powershell
flutter run -d chrome --dart-define=SUPABASE_URL=YOUR_URL --dart-define=SUPABASE_ANON_KEY=YOUR_KEY
```

Supabase handles login, registration, password reset and the destination list.
Favorites and bookings are still saved only on the device.

## What is built

- Animated splash and four onboarding screens
- Login, registration, guest mode
- Home, Explore, Search with filters and history
- Map with markers (OpenStreetMap, no API key)
- Destination details
- Booking with price breakdown and coupon `WAYFERN10`, booking history, cancel
- Wishlist, notifications, profile
- Settings with light and dark themes
- Current weather and a 5-day forecast for each destination, from [Open-Meteo](https://open-meteo.com) (free for non-commercial use)
- Reviews for each destination: read sample reviews and write, edit or delete your own (saved on the device)
- Hotels and activities on each destination page, with demo booking
- Community feed with photos, likes and comments
- Live chat room for each destination
- Trip planner: create and edit trips, and arrange destinations day by day (saved on the device)

## Not built yet

Google, Apple, phone and biometric login; packages; private messages; transport; real payments;
push notifications.

## Architecture

Follows the Flutter team's [app architecture guide](https://docs.flutter.dev/app-architecture):
MVVM with a data layer and a UI layer.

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
    repositories/      Abstract class plus implementations, one folder each
    services/          Wrappers for device storage and Supabase
  ui/
    core/              Theme, shared widgets, shared view models
    <feature>/
      view_models/     State and logic for the screen
      widgets/         The screen and its parts
  utils/               Result, validators
test/                  Mirrors lib/
testing/fakes/         Test doubles
```

Rules to keep when adding a feature:

- Widgets only display state and forward taps to their view model.
- View models talk to repositories, never to services directly.
- Repositories are the single source of truth for their data.
- Add the route in `routing/router.dart` and any new repository provider in `data/repositories/repository_providers.dart`.
## Photo credits

Sample photos load from Wikimedia Commons and Unsplash. Check each photo's
license before publishing the app. Ratings and prices are made up.

## Location

The home screen asks for the device location and sorts Nearby Destinations by
distance from it. Without permission it uses Istanbul. Tap the location name to
search for a city by hand (the choice is saved) or to switch back to the current
location.

The city name comes from OpenStreetMap's public Nominatim server, which receives
the position rounded to about 1 km. That server is for light use only, so switch
to a paid or self-hosted geocoder before releasing the app
([usage policy](https://operations.osmfoundation.org/policies/nominatim/)).
