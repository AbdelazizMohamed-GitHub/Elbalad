# Elbalad (البلد)

An Arabic-first Flutter app that connects people with local service providers: technicians, doctors, teachers, engineers and transport.

## Features

- Sign up and sign in with email/password or Google
- Browse service sectors and categories
- Search providers and filter by category, with recent search history
- Provider profiles with ratings and reviews
- Call or contact a provider directly from the app
- Pick and view provider locations on OpenStreetMap
- Edit your profile and upload a profile photo

## Tech Stack

| Area | Tools |
|---|---|
| UI | Flutter, Dart |
| State management | BLoC / Cubit |
| Navigation | go_router |
| Dependency injection | get_it |
| Authentication | Firebase Authentication, Google Sign-In |
| Database | Cloud Firestore |
| Image storage | Supabase Storage |
| Maps and location | flutter_map, geolocator |

## Architecture

The code is organised by feature, each split into data, domain and presentation layers, with the Repository pattern.

```
lib/
├── core/       # models, theme, router, services, shared widgets
├── features/   # auth, home, profile, settings, welcome
└── main.dart
```

## Getting Started

1. Clone and install:

   ```bash
   git clone https://github.com/AbdelazizMohamed-GitHub/Elbalad.git
   cd Elbalad
   flutter pub get
   ```

2. **Firebase:** run `flutterfire configure`, enable Email/Password and Google sign-in, and create a Firestore database. Set your own Google `serverClientId` in `lib/main.dart`.

3. **Supabase:** add Firebase under *Authentication → Third-Party Auth*, create a public bucket named `users`, and add a storage policy that limits each user to their own UID folder.

4. Create `lib/core/app/utils/app_keys.dart`:

   ```dart
   class AppKeys {
     static const String supbaseUrl = 'https://your-project.supabase.co';
     static const String supbaseApiKey = 'your-publishable-key';
   }
   ```

5. Run:

   ```bash
   flutter run
   ```

## Author

**Abdelaziz Mohamed**, Flutter Developer
[GitHub](https://github.com/AbdelazizMohamed-GitHub) · [LinkedIn](https://www.linkedin.com/in/abdelaziz-mohamed-dewedar/)
