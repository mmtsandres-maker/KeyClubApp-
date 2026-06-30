# Key Club App

A Key Club International–branded Flutter app for tracking volunteer hours and
service projects. No sign-in — it opens straight to the start screen.

## Features

### Start screen (`lib/screens/home_screen.dart`)
- **Volunteer Hours:** banner showing total hours in decimal format (e.g. `2.50`).
- **Add Service Project** button → opens the add-project form.
- **Current Service Projects** section listing every project with its
  **title, time, place, and description**, plus an **Active?:** indicator that
  shows a live, ticking stopwatch (`HH:MM:SS`) when active or **False** when not.
  Shows **No Service Projects Found.** when the list is empty.

### Add Service Project screen (`lib/screens/add_project_screen.dart`)
- Four fields: **Title**, **Time** (a **start → end** window via time pickers),
  **Place** (tap to drop a pin on Google Maps →
  `lib/screens/map_picker_screen.dart`), and **Description**.
- **Submit** shows *"Service Project Successfully Added"* when all four fields
  are filled, or *"Need more information"* if any is missing.

### Location monitoring (`lib/state/app_state.dart`)
A project is monitored only **inside its time window**. Once its start time of
day is reached, the app pings your location **every 15 seconds**:
- If you are within the geofence (75 m of the pin), the project becomes
  **active**, its stopwatch starts, and a push notification fires:
  *"<title> Is Now Active"*.
- When you leave the geofence, the stopwatch stops, the elapsed time is added to
  your **Volunteer Hours** (in decimal), and the project goes inactive.
- Once the window's **end time** passes, pinging stops; if you were still on
  site, the hours are finalized at that moment.

Active state is driven **solely by geofencing** — there is no manual toggle.
Projects and hours persist across launches via `shared_preferences`.

## Brand

Key Club International palette (`lib/theme/key_club_theme.dart`):
Blue `#003366` (primary) and Gold `#B49759` (accent), with supporting brand
swatches for status accents. Source: the official
[Key Club Brand Guide](https://www.keyclub.org/resources/key-club-brand-guide/).

## Setup

1. `flutter pub get`
2. **Google Maps key (required for map tiles):** in
   `android/app/src/main/AndroidManifest.xml` replace `YOUR_GOOGLE_MAPS_API_KEY`
   with a key that has the *Maps SDK for Android* enabled. The pin picker still
   works (tap-to-pin) before tiles load. For iOS, edit
   `ios/Runner/AppDelegate.swift`: add `import GoogleMaps` at the top and
   `GMSServices.provideAPIKey("YOUR_IOS_GOOGLE_MAPS_API_KEY")` as the first line
   of `didFinishLaunchingWithOptions` (use a key with *Maps SDK for iOS*
   enabled). The `import GoogleMaps` resolves after `pod install`, which runs on
   a Mac during `flutter run`/`flutter build ios`.
3. `flutter run` (grant location + notification permissions when prompted).

## Permissions
- **Location** (fine/coarse/background) — geofence pinging.
- **Notifications** (`POST_NOTIFICATIONS`, Android 13+) — the "Is Now Active" push.
