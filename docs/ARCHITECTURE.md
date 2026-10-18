# Architecture

## Layers

```
screens / widgets   →   providers (Riverpod)   →   repositories (interfaces)   →   ApiClient / Dio / local storage
       UI                state management            data access                       transport
```

- **UI never talks to the network.** Screens and widgets read providers. Providers call repository interfaces. Only `data/*_api_repository.dart` files use the API client.
- **One provider per repository** builds the real implementation:
  ```dart
  final farmsRepositoryProvider = Provider<FarmsRepository>(
    (ref) => ApiFarmsRepository(ref.watch(apiClientProvider)),
  );
  ```
  The app ships no sample data. Tests replace these providers with the in-memory fakes in `test/fakes/` (`fakeRepositoryOverrides()` in `test/helpers/`).
- **Features** (`lib/features/<name>/`) are vertical slices: `models/`, `data/`, `providers/`, `screens/`, `widgets/`. They import each other only through models and providers (e.g. the home dashboard watches `selectedFarmWeatherProvider` from `weather`).

## Core building blocks (`lib/core`)

| Area | Files | Notes |
|---|---|---|
| Config | `config/app_config.dart` | `--dart-define` values (API URL, external services, timeouts) |
| Network | `network/api_client.dart`, `api_exception.dart`, `json.dart`, `multipart.dart` | Unwraps `{success, data}`; maps the backend's status + message pairs to `ApiErrorCode`; emits "unauthorized" on 401; tolerant JSON readers; image upload parts the backend accepts |
| Storage | `storage/session_store.dart`, `key_value_store.dart` | JWT and cached user in secure storage; settings and on-device history in SharedPreferences (namespaced per user) |
| Settings | `settings/app_settings.dart` | Language, theme, calendar, weather alerts, onboarding |
| Share | `share/` | `ShareContent` (rendered as plain text and as an image card), the share sheet (Telegram, WhatsApp, SMS, other apps), `ShareService` (url_launcher links, share_plus) |
| Localization | `l10n/` | `context.l10n`, `AppLanguage`, Afaan Oromoo fallbacks |
| Theme | `theme/` | Material 3 light/dark schemes (leaf green, brand gold), semantic colors, spacing/radius/motion tokens |
| Utils | `utils/` | Locale-safe formatters, Ethiopian calendar and seasons, validators, error messages |
| Widgets | `widgets/` | Buttons, fields, async/empty/error/loading views, skeletons, cards, images, dialogs, pickers, location fields, Markdown renderer |

## State management (Riverpod 3)

- `Provider` for dependencies, `FutureProvider` for read-only async data, `NotifierProvider` / `AsyncNotifierProvider` for state with actions. `.family` is used for parameters and `.autoDispose` for screen-scoped state.
- `ProviderScope(retry: (_, _) => null)` turns off automatic retries. Every error is shown with an explicit **Try again** action.
- After an `await`, notifiers check `ref.mounted` before changing state.
- User-scoped providers watch `currentUserIdProvider`, so data resets when another farmer signs in on the same phone.

## Session and routing

- `AuthController` (`features/auth/providers/auth_providers.dart`) handles the session:
  - Restores the stored session at start-up and shows the cached profile immediately.
  - Re-validates the session with `GET /api/users/profile`.
  - Signs in, registers and logs out.
  - Turns any 401 into "session expired".
- go_router (`app/router/`) has:
  - Signed-out routes: splash, welcome, login, register, forgot/reset password.
  - A `StatefulShellRoute` with five tabs: Home, Diagnose, AI Chat, Community, Profile.
  - Full-screen detail routes.
- A single `resolveRedirect` function (unit-tested) applies the guards: splash while restoring, onboarding, login, then back to the deep link. Features navigate with typed helpers (`context.pushDiagnosisResult(id)`, `context.goChat(prompt: …)`).
- Tablets get a `NavigationRail` instead of the bottom bar. Page content is width-limited with `PageBody`.

## Home screen widget (Android)

`features/weather_widget/` shows today's weather and the first alert for the active farm on the home screen.

- **Dart renders, Kotlin places.** `WeatherWidgetData` builds every widget text in the app's language and saves it with home_widget. `FarmWeatherWidgetProvider.kt` only lays the strings out. The storage keys are defined in `weather_widget_data.dart` and copied in the Kotlin file, so change both together.
- **In the app:** `weatherWidgetSyncProvider` (watched by the app root) saves the active farm's forecast whenever it loads. After sign-out it saves a sign-in prompt and removes the farm, so a shared phone shows no farm data.
- **Without the app:** Android redraws the widget every 2 hours. When the forecast is older than 90 minutes, the provider starts `weatherWidgetBackgroundCallback` (a background Dart isolate, registered in `bootstrap()`), which fetches Open-Meteo for the saved farm and saves new texts. The ↻ button does the same. A forecast older than 6 hours, or from another day, is never shown as today's weather.
- Tapping the widget opens the weather screen (`WidgetLaunchHandler` in the main shell).
- iOS has no widget yet: it needs a WidgetKit extension and an App Group set up in Xcode. On iOS the store does nothing.

## Localization

- ARB files live in `lib/l10n/`. Keys are prefixed by feature (`chat…`, `weather…`) or are shared (`common…`, `error…`, `validation…`). Run `flutter gen-l10n` after editing.
- `intl` has no Afaan Oromoo data. Never call `DateFormat` with the app locale; use `formattersProvider` (`AppFormatters`), which is Ethiopian-calendar aware.
- AI endpoints receive the app language (`en`/`am`/`om`), so answers come back in the farmer's language.
- Notifications are stored as structured data and rendered at display time, so they follow language changes.

## Adding a feature

1. Create `lib/features/<name>/{models,data,providers,screens,widgets}`.
2. Define the repository interface and implement the API version (following the real backend contract). Add an in-memory fake in `test/fakes/` and register it in `fakeRepositoryOverrides()`.
3. Add the repository provider, plus the state providers.
4. Add routes in `app/router/app_routes.dart` and `app_router.dart`, with a navigation helper.
5. Add ARB keys in all three languages, then run `flutter gen-l10n`.
6. Add tests: models from real JSON, API repository with `FakeHttpAdapter`, notifiers with fakes, and the main widget states.
