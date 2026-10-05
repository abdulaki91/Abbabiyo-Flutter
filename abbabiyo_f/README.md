# AbbAbiyo (Flutter)

AbbAbiyo is an AI-powered agricultural assistant for Ethiopian farmers, in **Afaan Oromoo, Amharic and English**. This is the Flutter frontend; the Node.js backend lives in `Backend/`.

| Feature | What it does |
|---|---|
| Authentication | Phone + password login and registration (region → zone → woreda), secure session, logout, password reset with an SMS code |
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
# 1. Start the backend (MySQL running, Backend/.env configured; PORT=6000)
cd Backend && npm install && npm run dev

# 2. Run the app. Debug builds use the local backend by default:
#    http://10.0.2.2:6000 on the Android emulator, http://localhost:6000 elsewhere.
flutter pub get
flutter run

# A physical phone needs your computer's LAN address:
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:6000
```

VS Code users can pick the local or production backend from **Run and Debug** (`.vscode/launch.json`).

| `--dart-define` | Default | Purpose |
|---|---|---|
| `API_BASE_URL` | debug: local backend (see above); release: `https://abbabiyo-backend.abdulaki.com` | Backend origin (REST under `/api`) |
| `DISEASE_DETECTOR_URL` | Hugging Face maize classifier | Image classifier used for disease detection |
| `OPEN_METEO_BASE_URL` | `https://api.open-meteo.com/v1` | Weather API |

Password reset codes are sent by SMS. Locally the backend writes them to `Backend/logs/sms-outbox.log` instead (`SMS_PROVIDER=log`); see [docs/BACKEND_INTEGRATION.md](docs/BACKEND_INTEGRATION.md#password-reset) to configure a real SMS gateway.

> On 2026-10-04 the production host returned a hosting-provider 404 page, so the backend did not appear to be deployed.

### Windows: keep the pub cache on the project's drive

Kotlin's incremental compiler fails ("Could not close incremental caches … different roots") when Flutter plugins (in the pub cache) and the project are on different drives. This machine's `PUB_CACHE` user variable points to `E:PubCache`, the project's drive. If you move the project to another drive, move the cache too (set `PUB_CACHE`, restart the IDE, run `flutter pub get`).

## Quality checks

```bash
dart format lib test
flutter gen-l10n          # after editing lib/l10n/*.arb
flutter analyze           # must report: No issues found!
flutter test              # unit + widget tests (offline, with fakes)

# End-to-end check against the running local backend (creates test data):
flutter test test/live --dart-define=LIVE_API_URL=http://localhost:6000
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
    providers/               Riverpod state management
    screens/, widgets/       UI
  l10n/                      app_en.arb, app_am.arb, app_om.arb (+ generated/)
test/                        mirrors lib/; in-memory fakes of every repository in test/fakes/;
                             helpers in test/helpers/; live backend checks in test/live/
```

Read more:
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md): layers, state management, routing, theming, localization, how to add a feature.
- [docs/BACKEND_INTEGRATION.md](docs/BACKEND_INTEGRATION.md): which screen calls which endpoint, the backend gaps (what is kept on-device), and backend issues found while integrating.

## Localization

All visible text comes from `lib/l10n/app_<lang>.arb`. Afaan Oromoo (`om`) has no built-in Flutter Material localizations, so the app supplies fallbacks (`core/l10n/fallback_localizations.dart`). Dates use the Ethiopian calendar by default for Afaan Oromoo and Amharic; users can change this in Settings.

Native speakers should review the Amharic and Afaan Oromoo translations before release.
