# Releasing Abbabiyo

How to ship the app and backend to production. Follow the sections in order: the backend goes first, because the new app needs it and the backend change is safe for the old app.

## 1. Deploy the backend

The backend must be updated before the app is released. This version:
- requires sign-in for the AI endpoints;
- keeps each user's farms private;
- signs out other devices when a password changes;
- adds moderation: reports, blocking, bans and the admin page;
- receives the app's error reports;
- serves the update policy, the privacy policy and the terms of use.

1. Upload `Backend/` (except `node_modules/`, `.env`, `logs/`, `uploads/`) to the cPanel app folder.
2. Delete the server's old `node_modules/`, then run `npm install`. Several dependencies were upgraded for security fixes (multer 2, axios, express). `package-lock.json` is not in the repository, so a fresh install is what picks up the fixed versions.
3. Set these environment variables in cPanel (or the server's `.env`), then restart the Node.js app:

| Variable | Required | Notes |
|---|---|---|
| `NODE_ENV` | yes | `production` |
| `JWT_SECRET` | yes | Long random value: `node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"`. The server **refuses to start** in production when it is missing or a placeholder from `.env.example`. Changing it signs everyone out. |
| `ADMIN_TOKEN` | yes | Password of the admin page `/admin` (reports, app errors, deletion requests). At least 24 random characters; generate it like `JWT_SECRET`. Without it the admin page is off. Keep it secret: it allows deleting content and accounts. |
| `GEMINI_API_KEY` | yes | Enable billing on the key: the free tier's small daily quota is shared by all users. |
| `SMS_PROVIDER` | yes | `afromessage`. With the default `log`, password reset codes are never sent to users (the server logs a warning at startup). |
| `AFROMESSAGE_TOKEN` | yes | Plus `AFROMESSAGE_IDENTIFIER_ID` / `AFROMESSAGE_SENDER` if your account needs them. Send one real reset code to yourself before release. |
| `LATEST_APP_BUILD`, `LATEST_APP_VERSION` | after a release | The newest build in the store, e.g. `9` and `2.0.0`. Older apps show "A new version is available". |
| `MIN_APP_BUILD` | when needed | Builds below it are blocked with "Update required". Raise it only when old builds break against the backend. Default 0. |
| `APP_UPDATE_URL` | no | Store page opened by "Update". Defaults to the Play Store listing. |
| `REPORT_HIDE_THRESHOLD` | no | Posts and comments are hidden once this many users report them. Default 3. |
| `AI_REQUESTS_PER_HOUR` | no | AI requests per user per hour (chat, prescriptions, recommendations). Default 60. |
| `DB_*`, `PORT`, `CORS_ORIGIN` | as before | |

4. Check:
   - `GET /health` → 200
   - `GET /health/db` → 200
   - `GET /api/app/config` shows your build numbers
   - `/privacy` and `/terms` show the policies
   - `/delete-account` shows the deletion form
   - `/admin` signs in with `ADMIN_TOKEN`

   `/health/ai` uses Gemini quota and is limited to 10 calls per hour for everyone.
5. Copy the old server's `uploads/` folder into the new `Backend/uploads/` so old post photos and avatars load again (see BACKEND_INTEGRATION.md, "Image URLs are stored with the host").

On startup the server adds the new tables and columns by itself (`posts.hiddenAt`, `comments.hiddenAt`, `users.communityBannedAt`, `content_reports`, `user_blocks`, `client_errors`). Back up the database first anyway: cPanel → phpMyAdmin → Export.

App builds made before this backend version send no token to the AI endpoints, so their chat and disease detection answer "session expired". Rebuild any test installs.

## 2. Signing key (once per machine)

The Play Store listing `com.abdulaki.Abbabiyo` already exists (React Native app, versionCode 8). Updates must be signed with that listing's **upload key**:

- **Built with Expo EAS:** run `eas credentials` in the old React Native project, choose Android → production → Keystore → *Download*. You get the `.jks` file, its alias and both passwords.
- **Key lost:** Play Console → *Test and release* → *App integrity* → *App signing* → *Request upload key reset*. This only works when Play App Signing is on.

Keep the keystore **outside the repository** and back it up. Then create `android/key.properties` (git-ignored):

```properties
storeFile=E:/keys/abbabiyo-upload.jks
storePassword=...
keyAlias=...
keyPassword=...
```

`storeFile` is absolute, or relative to `android/app/`. Without this file, release builds are signed with the debug key, and Gradle prints a warning. That is fine for `flutter run --release`, but Play rejects the upload.

## 3. Version

In `pubspec.yaml`, set `version: <name>+<code>`. `<code>` (Android versionCode / iOS build number) must be higher than every build uploaded before; the React Native app reached 8. The app reads both values at runtime (Settings → About, error reports, update check).

After the release is live in the store, set `LATEST_APP_BUILD` / `LATEST_APP_VERSION` on the backend.

## 4. Check and build

```bash
flutter pub get
flutter gen-l10n
flutter analyze                       # No issues found!
flutter test                          # all pass
# Once, against the deployed backend (creates and deletes a test account, uses AI quota):
flutter test test/live --dart-define=LIVE_API_URL=https://abbabiyobackflut.abdulaki.com

# Android App Bundle for the Play Store
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols/<name>+<code>

# APK for installing directly on phones (not for the Play Store)
flutter build apk --release --obfuscate --split-debug-info=build/symbols/<name>+<code>
```

Upload `build/app/outputs/bundle/release/app-release.aab`. You can ignore the build warning "The generated ELF library contains unobfuscated DWARF debugging information": the Android build strips `libapp.so` before packaging (checked on 2026-10-09, Flutter 3.47.6: the bundled library has no debug sections).

Keep the `build/symbols/<name>+<code>` folder for every release you upload. The error reports on the admin page carry obfuscated stack traces, and they can only be read with it. Copy the stack trace into a file, then:

```bash
flutter symbolize -i <stack-trace-file> -d build/symbols/<name>+<code>/app.android-arm64.symbols
```

iOS (on a Mac with an Apple Developer account): open `ios/Runner.xcworkspace`, set the signing team for *Runner*, then:

```bash
flutter build ipa --release --obfuscate --split-debug-info=build/symbols/ios-<name>+<code>
```

## 5. Store listing and policy forms

| Item | Value |
|---|---|
| Privacy policy URL | `https://abbabiyobackflut.abdulaki.com/privacy` (also linked in the app: Settings → About) |
| Terms of use | `https://abbabiyobackflut.abdulaki.com/terms` (accepted when registering; Settings → About) |
| Account deletion URL | `https://abbabiyobackflut.abdulaki.com/delete-account` (in the app: Profile → Delete account) |
| Location permission | Foreground only, used to fill in a farm's coordinates |
| User-generated content | Yes: the community. Users can report posts, comments and users and block users; reported content is hidden after `REPORT_HIDE_THRESHOLD` reports and reviewed on `/admin`. |

Review `Backend/public/privacy-policy.html` and `terms.html` before publishing. They describe what the app does today, and you are responsible for them. Update them whenever data handling changes, for example when you add push notifications.

**Play Data safety form** (matches the privacy policy):

| Data type | Collected | Shared | Purpose |
|---|---|---|---|
| Name, phone number | yes | no | Account management |
| Precise location (farm coordinates) | yes | yes (Open-Meteo for weather) | App functionality |
| Photos | yes | yes (crop photos go to the disease classifier) | App functionality |
| User-generated content (posts, comments, AI questions, reports) | yes | yes (questions go to Google Gemini) | App functionality |
| App info and performance: crash logs, diagnostics (error reports) | yes | no | Analytics (fixing errors) |

For every row: encrypted in transit, and users can request deletion. No data is used for ads.

## 6. Moderating and monitoring (`/admin`)

Sign in to `https://abbabiyobackflut.abdulaki.com/admin` with `ADMIN_TOKEN`. It works on a phone browser.

- **Reports.** The stores expect reports to be handled within 24 hours, and the terms promise to aim for that. Check at least daily.
  - *Keep* dismisses the reports and shows the content again.
  - *Remove* deletes it.
  - *Remove and ban author* also stops the author from posting and commenting. Banned users keep the rest of the app; lift a ban under *Banned users*.
  - A reported user (rather than a post) can be banned directly.
- **App errors.** Errors from the app, grouped by error and build, with how often they happened.
  - Read stack traces with `flutter symbolize` (section 4).
  - *Mark fixed* removes an entry; it comes back if it happens again.
  - Native crashes and freezes (ANRs) are not in this list; they appear in Play Console → Android vitals.
- **Deletion requests** from the website. *Delete account and mark done* deletes the account with that phone number, including its photos. Process them within 30 days, as the page promises.

## 7. After release

- Watch `Backend/logs/access.log` and the Node.js app's error log in cPanel. Unexpected errors are logged with their stack trace; clients only see "Internal Server Error".
- Rate limits are kept in memory per Node.js process: a restart resets them, and each Passenger worker counts separately.
- To force everyone onto a new build, for example after a breaking backend change: release it, wait until it is live, then set `MIN_APP_BUILD` to its build number.
