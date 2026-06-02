# Heaven Memorial

A production-ready Flutter grief-support mental health tracker app built with Clean Architecture.

---

## Tech Stack

| Layer | Library |
|---|---|
| State | flutter_riverpod + hooks_riverpod |
| Navigation | go_router (ShellRoute) |
| Backend | Supabase (auth, DB, storage, realtime) |
| Subscriptions | RevenueCat (purchases_flutter) |
| Local cache | Hive + FlutterSecureStorage |
| Encryption | encrypt (AES-256-CBC) |
| DI | get_it (manual) |
| Models | freezed + json_serializable |
| Maps | google_maps_flutter + geolocator |
| Audio | just_audio + audio_service |

---

## Prerequisites

- Flutter SDK ≥ 3.22.0 / Dart ≥ 3.3.0
- A [Supabase](https://supabase.com) project
- A [RevenueCat](https://revenuecat.com) account
- A Google Maps API key (with Maps SDK for iOS & Android enabled)

---

## Setup

### 1. Scaffold native platform files

```bash
flutter create . --project-name heaven_memorial
```

> This adds `android/`, `ios/`, `web/`, etc. without overwriting existing Dart files.

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Run code generation

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Configure `.env`

Edit `.env` in the project root:

```
SUPABASE_URL=https://YOUR_PROJECT.supabase.co
SUPABASE_ANON_KEY=YOUR_ANON_KEY
REVENUECAT_IOS_KEY=appl_XXXXXXXXXX
REVENUECAT_ANDROID_KEY=goog_XXXXXXXXXX
GOOGLE_MAPS_API_KEY=AIzaXXXXXXXXXXX
```

### 5. Run Supabase migration

In your Supabase dashboard → SQL Editor, paste and run:

```
supabase/migrations/001_initial_schema.sql
```

### 6. Android platform config

In `android/app/src/main/AndroidManifest.xml` inside `<application>`:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="${GOOGLE_MAPS_API_KEY}"/>
```

Permissions (before `<application>`):
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
```

### 7. iOS platform config

In `ios/Runner/Info.plist` add:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>To find grief support services near you.</string>
<key>NSMicrophoneUsageDescription</key>
<string>For recording audio journal entries.</string>
<key>UIBackgroundModes</key>
<array>
  <string>audio</string>
  <string>fetch</string>
</array>
```

In `ios/Runner/AppDelegate.swift`:
```swift
GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")
```

### 8. Run

```bash
flutter run
```

---

## Project Structure

```
lib/
├── app/              # App entry, router, theme
├── core/             # Constants, errors, utils, extensions
├── domain/           # Entities, repositories (abstract), use cases
├── data/             # Models (freezed), datasources, repository impls
├── presentation/     # Providers (Riverpod), widgets, screens
└── injection/        # get_it DI container
supabase/
└── migrations/       # SQL schema
assets/
├── images/
├── icons/            # Place google.png, apple.png social icons here
└── lottie/
```

---

## RevenueCat Setup

1. Create a project in RevenueCat dashboard
2. Add your iOS / Android apps
3. Create a product `tenang_monthly` and `tenang_yearly` in App Store / Play Store
4. Create an Entitlement named `premium` in RevenueCat and attach both products
5. Copy API keys to `.env`

---

## Notes

- All `*.freezed.dart` and `*.g.dart` files are generated — run `build_runner` before building
- Hive uses JSON string storage (no TypeAdapters) to avoid code-gen conflicts with freezed
- Documents are AES-256-CBC encrypted before upload; decryption key is stored in FlutterSecureStorage
