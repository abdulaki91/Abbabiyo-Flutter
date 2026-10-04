# AbbAbiyo (Flutter)

AbbAbiyo is an AI-powered agricultural assistant for Ethiopian farmers, in **Afaan Oromoo, Amharic and English**. This is the Flutter frontend. It uses the existing Node.js backend in `Backend/` unchanged.

| Feature | What it does |
|---|---|
| Authentication | Phone + password login and registration (region → zone → woreda), secure session, logout, password-reset screens |
| Home dashboard | Greeting, local weather, Ethiopian season, quick actions, AI farming recommendations, recent activity |
| AI crop disease detection | Take or choose a maize leaf photo → disease, confidence, description, treatment and prevention advice, history |
| Treatments | Recommended medicines with usage text, related disease, farming advice and pesticide-safety warnings |
| Weather | Current conditions, 24-hour and 14-day forecasts, season tips, per farm |
| AI farmer chat | Conversations with AbbAbiyo AI, suggested questions, typing indicator, retry, history |
| Community | Feed, posts with photos, likes, comments, my posts |
| Farm locations | Farms with GPS coordinates; the active farm drives weather and recommendations |
| Profile & settings | Edit profile and photo, change password, delete account, language, theme, calendar |
| Notifications | On-device inbox: weather alerts, diagnosis results, activity on your posts |

## Run it

Requirements: Flutter 3.47+ (Dart 3.13), Android SDK or Xcode.

```bash
flutter pub get

# 1. Demo mode: no backend needed, realistic sample data.
#    Log in with 0911223344 / abbabiyo
flutter run --dart-define=USE_MOCK_DATA=true

# 2. Local backend (Backend/ running on port 3000; 10.0.2.2 = host from the Android emulator)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000

# 3. Production backend (default URL: https://abbabiyo-backend.abdulaki.com)
flutter run
```

VS Code users can pick the same three setups from **Run and Debug** (`.vscode/launch.json`).

| `--dart-define` | Default | Purpose |
|---|---|---|
| `API_BASE_URL` | `https://abbabiyo-backend.abdulaki.com` | Backend origin (REST under `/api`) |
| `USE_MOCK_DATA` | `false` | Use mock repositories everywhere |
| `DISEASE_DETECTOR_URL` | Hugging Face maize classifier | Image classifier used for disease detection |
| `OPEN_METEO_BASE_URL` | `https://api.open-meteo.com/v1` | Weather API |

> On 2026-10-04 the production host returned a hosting-provider 404 page, so the backend did not appear to be deployed. Use demo mode or a local backend until it is.

## Quality checks

```bash
dart format lib test
flutter gen-l10n          # after editing lib/l10n/*.arb
flutter analyze           # must report: No issues found!
flutter test              # unit + widget tests
```

## Project structure

```
lib/
  main.dart, app/            bootstrap, MaterialApp, go_router (routes, auth redirects, bottom-nav shell)
  core/                      config, network (Dio API client, errors), storage, settings,
                             theme, l10n, utils (formatters, Ethiopian calendar, validators), shared widgets
  features/<feature>/
    models/                  immutable models with tolerant JSON parsing
    data/                    <feature>_repository.dart (interface)
                             <feature>_api_repository.dart (real backend)
                             <feature>_mock_repository.dart + mock/ (sample data)
    providers/               Riverpod state management
    screens/, widgets/       UI
  l10n/                      app_en.arb, app_am.arb, app_om.arb (+ generated/)
test/                        mirrors lib/; helpers in test/helpers/
```

Read more:
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md): layers, state management, routing, theming, localization, how to add a feature.
- [docs/BACKEND_INTEGRATION.md](docs/BACKEND_INTEGRATION.md): which screen calls which endpoint, the backend gaps (what is mocked or on-device, and the endpoints the UI expects), and backend issues found while integrating.

## Localization

All visible text comes from `lib/l10n/app_<lang>.arb`. Afaan Oromoo (`om`) has no built-in Flutter Material localizations, so the app supplies fallbacks (`core/l10n/fallback_localizations.dart`). Dates use the Ethiopian calendar by default for Afaan Oromoo and Amharic; users can change this in Settings.

Native speakers should review the Amharic and Afaan Oromoo translations before release.
