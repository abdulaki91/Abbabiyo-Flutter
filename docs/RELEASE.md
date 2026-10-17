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

This app updates the existing Play Store listing `com.abdulaki.Abbabiyo` (the earlier React Native version, in closed testing). With **Play App Signing**, Google keeps the key that signs the APKs users install, and every bundle you upload must be signed with the listing's registered **upload key**.

The listing's upload key is the React Native app's key, which Expo EAS created and still stores (Expo account `abdulaki`, project Abbabiyo, build credentials `Hg2iqlN6_r (Default)`). It was downloaded on 2026-10-09:

| | |
|---|---|
| Keystore | `E:\keys\abbabiyo-expo-upload.jks` (JKS, valid until 2052) |
| Key alias | `c48357377ec2419855ec16a63de72adb` |
| Passwords | in `android/key.properties` (git-ignored) |
| SHA-1 | `C7:53:A0:52:70:39:29:FF:A5:0B:C6:A7:34:C7:73:09:37:5E:13:21` |

To download it again, run `npx eas-cli credentials -p android` in the React Native project, choose *production* → *Keystore* → *Download existing keystore* → the *(Default)* build credentials. The project's dependencies must be installed first (`npm ci`).

**Back up the keystore and `key.properties` together**, outside this computer: a password manager, or an encrypted USB drive or cloud folder. Never commit them.

If the upload key is lost or leaked, create a new one (`keytool -genkeypair -keystore new-upload.jks -storetype PKCS12 -alias upload -keyalg RSA -keysize 4096 -validity 10000`) and export its certificate (`keytool -export -rfc -keystore new-upload.jks -alias upload -file upload_certificate.pem`). Then upload the certificate at Play Console → *Test and release* → *App integrity* → *App signing* → *Request upload key reset*.

On another computer, copy the keystore and create `android/key.properties`:

```properties
storeFile=E:/keys/abbabiyo-expo-upload.jks
storePassword=...
keyAlias=c48357377ec2419855ec16a63de72adb
keyPassword=...
```

`storeFile` is absolute, or relative to `android/app/`. Without this file, release builds are signed with the debug key, and Gradle prints a warning. That is fine for `flutter run --release`, but Play rejects the upload.

APKs you build yourself are signed with the upload key, while the Play Store installs copies signed by Google's key. A phone with a self-built APK must uninstall it before installing from the Play Store, and the other way around.

## 3. Version

In `pubspec.yaml`, set `version: <name>+<code>`. `<code>` (Android versionCode / iOS build number) must be higher than every build uploaded before. The React Native app's EAS builds reached 17, so the first Flutter release is `2.0.0+18`. The app reads both values at runtime (Settings → About, error reports, update check).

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

   The icon, feature graphic and listing text are in `store-listing/`, which also covers publishing on APKPure. Don't reuse the React Native project's `store-listing-content.md`: it lists features this app doesn't have (offline mode, voice, market prices).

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
