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

## 2. Signing key

Abbabiyo is published as a new Play Store app, `com.abdulaki.Abbabiyo`, with **Play App Signing**: Google keeps the key that signs the APKs users install. You sign uploads with your own **upload key**.

The upload key was created on 2026-10-09:

| | |
|---|---|
| Keystore | `E:\keys\abbabiyo-upload.jks` (PKCS12, alias `upload`, valid until 2054) |
| Passwords | in `android/key.properties` (git-ignored) |
| SHA-1 | `C3:8C:50:05:4D:F5:35:3B:A1:C5:DF:DD:67:64:37:67:A3:FD:73:C9` |
| SHA-256 | `97:C1:24:06:BE:C9:85:01:4B:AB:B6:90:B8:C0:4B:84:C2:0E:11:96:AE:50:E1:97:9C:8D:9C:ED:C2:6C:9E:A4` |

**Back up the keystore and `key.properties` together**, outside this computer: a password manager, or an encrypted USB drive or cloud folder. Never commit them.

If the upload key is lost or leaked, Play Console → *Test and release* → *App integrity* → *App signing* → *Request upload key reset* lets you register a new one.

On another computer, copy the keystore and create `android/key.properties`:

```properties
storeFile=E:/keys/abbabiyo-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

`storeFile` is absolute, or relative to `android/app/`. Without this file, release builds are signed with the debug key, and Gradle prints a warning. That is fine for `flutter run --release`, but Play rejects the upload.

APKs you build yourself are signed with the upload key, while the Play Store installs copies signed by Google's key. A phone with a self-built APK must uninstall it before installing from the Play Store, and the other way around.

## 3. Version

In `pubspec.yaml`, set `version: <name>+<code>`. `<code>` (Android versionCode / iOS build number) must be higher than every build uploaded before. The app reads both values at runtime (Settings → About, error reports, update check).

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

### First release: create the app

1. **Create the app.** Play Console → *Create app*: name **Abbabiyo**, default language English, *App*, *Free*. The package name is taken from the first bundle you upload (`com.abdulaki.Abbabiyo`) and can never change.
2. **App access.** Every feature needs a login, so reviewers need an account:
   - Create a test account on the production backend (any 09… number and a password).
   - Add it under *App content* → *App access* → *All or some functionality is restricted*, with a short note: register region, then use Community, Diagnose and AI Chat.
   - Keep that account; don't delete it.
3. **Testing before production.** Personal developer accounts created after November 2023 must run a **closed test with at least 12 testers for 14 days** before they can apply for production access. Organisation accounts and older personal accounts can upload to production directly. Either way, start with *Internal testing* to check the Play-installed build yourself.
4. **Store listing.** You need:
   - an app icon, 512 × 512 PNG;
   - a feature graphic, 1024 × 500;
   - at least 2 phone screenshots;
   - a short description (80 characters) and a full description.

   Material from the earlier React Native project may help (`Abbabiyo-Mobile-App/Frontend/store-listing-content.md`).

### App content forms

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

**Other forms:**
- *Ads*: no.
- *Content rating* (IARC questionnaire): users can interact and share content (the community); no violence, sexual content, gambling or purchases.
- *Target audience*: 18 and over (farmers). This keeps the app out of the Families policy.
- *News app*, *Government app*, *Financial features*: no.
- *Health*: no. The app gives crop advice, not human health advice.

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
