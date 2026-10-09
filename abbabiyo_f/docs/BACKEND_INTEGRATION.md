# Backend integration

The app talks to the Node.js backend in `Backend/`, hosted at `https://abbabiyobackflut.abdulaki.com`. REST base: `${API_BASE_URL}/api` (see the README to use a local backend). Health checks: `GET /health`, `/health/db`, `/health/ai`.

- Responses use the envelope `{success, data, message?}`.
- Errors use `{success: false, error: {message, code?}}`.
- Business errors use a matching HTTP status and a stable `error.code` (`INVALID_CREDENTIALS`, `PHONE_ALREADY_REGISTERED`, `CURRENT_PASSWORD_INCORRECT`, `SESSION_EXPIRED`, `NOT_FOUND`, `FORBIDDEN`, `VALIDATION_ERROR`, `FARM_COORDINATES_MISSING`, `AI_RATE_LIMITED`, `COMMUNITY_BANNED`, `TOO_MANY_REQUESTS`, plus the password reset codes below). `ApiErrorMapper` (`lib/core/network/api_exception.dart`) maps the code. It falls back to the status and the English message text, which older backend versions sent with HTTP 500, and those messages are kept word for word. The UI always shows localized text.
- Unexpected server errors answer `500 "Internal Server Error"` in production; the details are only in the server log.
- Every endpoint except login, signup, password reset, `/app/*` and reading posts/comments needs `Authorization: Bearer <token>`. The app also sends its token when reading posts and comments, so the backend can leave out hidden content and users the caller blocked.

## Endpoint map

| Feature | Repository (API implementation) | Endpoints |
|---|---|---|
| Auth | `features/auth/data/auth_api_repository.dart` | `POST /auth/login`, `POST /auth/signup`, `GET /users/profile` (session check) |
| Password reset | `features/auth/data/auth_api_repository.dart` | `POST /auth/forgot-password`, `POST /auth/reset-password` (see below) |
| Profile | `features/profile/data/profile_api_repository.dart` | `PUT /users/profile` (JSON, or multipart with `profilePicture`), `PUT /users/change-password` (answers `{user, token}`, see Sessions), `DELETE /users/account` |
| Farms | `features/farms/data/farms_api_repository.dart` | `GET /farm-locations/:userId`, `POST /farm-locations`, `PUT /farm-locations/:id`, `DELETE /farm-locations/:userId/:id`. Only the signed-in user's farms: a `userId` in the path must be theirs (`403` otherwise), one in the body is ignored |
| Recommendations | `features/home/data/recommendations_api_repository.dart` | `POST /recommendations` `{farmerId, farmId, language}`; `farmerId` must be the signed-in user |
| Disease detection | `features/diagnosis/data/disease_detection_api_repository.dart` | classifier `POST {DISEASE_DETECTOR_URL}` (multipart `file`, no token), then `POST /gemini/prescribe` `{detectedDisease, language}` |
| AI chat | `features/chat/data/chat_repository.dart` | `POST /gemini/ask` `{prompt, language}`; `prompt` up to 12,000 characters |
| Community | `features/community/data/community_api_repository.dart` | `GET/POST /posts`, `GET/PUT/DELETE /posts/:id`, `GET /posts/author/me`, `POST /posts/:id/like`, `GET /comments/post/:id`, `POST /comments`, `PUT/DELETE /comments/:id` |
| Moderation | `features/moderation/data/moderation_api_repository.dart` | `POST /reports` `{targetType: post|comment|user, targetId, reason, details?}`, `POST/DELETE /users/:id/block`, `GET /users/blocked` (see Moderation) |
| Update check | `core/update/app_update.dart` | `GET /app/config` → `{minBuild, latestBuild, latestVersion, updateUrl}` |
| Error reports | `core/errors/error_reporter.dart` | `POST /app/errors` `{errorType, message, stack, context, fatal, appVersion, buildNumber, platform, osVersion, locale}` |
| Weather | `features/weather/data/weather_api_repository.dart` | Open-Meteo `GET /forecast` (see gaps) |

Request and response details, including every quirk the client handles, are documented next to each method.

The quirks the client handles:
- Post create returns the bare post, while other endpoints wrap it in `{post}`.
- Comment edits must include `postId`.
- `lat`/`lon` arrive as strings inside the profile.
- Prescription fields are not schema-validated.

## Moderation

- **Reports.** `reason` is one of `spam`, `abuse`, `misinformation`, `inappropriate` or `other`. A user reports a target once; repeats are accepted and counted once (`alreadyReported`). Reporting your own content answers `400`.
- **Auto-hide.** Posts and comments reported by `REPORT_HIDE_THRESHOLD` (default 3) different users get `hiddenAt` and leave every feed and comment list until reviewed. Their author still sees them in "My posts" (`hidden: true`, shown as "Under review").
- **Blocking** is one-way: the blocker no longer sees the blocked user's posts and comments. The blocked user is not told.
- **Bans.** A moderator can ban a user from the community (`users.communityBannedAt`). Posting, commenting and editing then answer `403 COMMUNITY_BANNED`; the rest of the app keeps working.
- **Admin API.** `/api/admin/*` needs the header `X-Admin-Token: <ADMIN_TOKEN>` and is used by the admin page `/admin`:
  - `GET /summary`
  - `GET /reports`
  - `POST /reports/resolve` `{targetType, targetId, action: dismiss|remove, banAuthor?}`
  - `GET /users/banned`, `POST /users/:id/ban`, `POST /users/:id/unban`
  - `GET /errors`, `DELETE /errors/:id`
  - `GET /deletion-requests`, `POST /deletion-requests/:id/complete`
- **The app.** Report and block are in the menu of other users' posts and comments. Blocked users are listed in Profile → Blocked users. Before a user's first post or comment the app asks them to agree to the community rules (stored per user on the device). Registering means agreeing to the terms at `/terms`.

## Error reports and updates

- The app sends unexpected errors to `POST /app/errors`. Expected failures (API errors, network errors, failed image downloads) are not sent. Each distinct error is sent once per session, at most 15 per session, and reports made offline are sent on the next start. Off in debug builds unless `--dart-define=ERROR_REPORTING=true`.
- The backend groups reports by fingerprint (error type, message without numbers, first stack frames without run-specific addresses) and app build, counting repeats. Rows not seen for 90 days are deleted.
- `GET /app/config` is read once per start. Below `minBuild` the app shows a blocking "Update required" screen; below `latestBuild` it shows a dismissible banner on the home screen. Any failure counts as "up to date".

## Sessions and limits

- A token carries a stamp derived from the user's password hash. Changing or resetting the password signs out every earlier session (`401 SESSION_EXPIRED`). `PUT /users/change-password` returns a new token, and the app stores it so the device that made the change stays signed in. Tokens issued before this check existed carry no stamp and stay valid until they expire.
- A `401` always means the token is invalid. Database outages answer `500`, so they never sign users out.
- AI endpoints (`/gemini/ask`, `/gemini/prescribe`, `/recommendations`) allow `AI_REQUESTS_PER_HOUR` requests (default 60) per user per hour, shared between them: `429 AI_RATE_LIMITED`.
- Login allows 10 failed attempts per phone number per 15 minutes: `429 TOO_MANY_REQUESTS`.
- Reports: 30 per user per hour. Error reports: 100 per IP per 15 minutes. Web deletion requests: 20 per IP per hour. Failed admin sign-ins: 20 per IP per 15 minutes.
- GET requests from the app (and the backend's Open-Meteo call) are retried twice after connection failures and 502/503/504 answers. Other methods are never retried.
- Feed and comment pages are capped at 100 items per request.
- Limits are kept in each Node.js process's memory (see RELEASE.md).

## Password reset

Backend files:
- `Backend/src/services/passwordReset.service.js` (rules)
- `Backend/src/services/sms.service.js` (SMS delivery)
- `Backend/src/models/passwordReset.model.js`
- the `password_resets` table (created on startup)

### `POST /api/auth/forgot-password`

Request: `{phoneNumber, language?}`, where `language` is `en`, `am` or `om` and sets the SMS language.

Response:
```json
{"success": true, "data": {"expiresInSeconds": 600, "resendAfterSeconds": 60}}
```

- The response is the same for unregistered numbers, so the endpoint can't be used to find accounts.
- A new code invalidates the number's older codes.
- Limits per number: one code per 60 seconds and 5 per hour. Over the limit: `429 TOO_MANY_REQUESTS`.
- Limit per IP: 10 requests per 15 minutes.
- If the SMS can't be sent: `503 SMS_SEND_FAILED`.

### `POST /api/auth/reset-password`

Request: `{phoneNumber, code, newPassword}`. Success returns `200` with `data: null`, and the user then logs in.

- The code has 6 digits and is valid for 10 minutes.
- Each code works only once.
- A code is invalidated after 5 wrong guesses.
- Errors:
  - `400 RESET_CODE_INVALID` for a wrong, expired, used or locked-out code.
  - `400 VALIDATION_ERROR` for a malformed code or a password shorter than 6 characters.
- Limit per IP: 20 requests per 15 minutes.
- Only an HMAC-SHA256 of each code is stored, keyed with `JWT_SECRET`.

### SMS configuration (`Backend/.env`)

| Variable | Meaning |
|---|---|
| `SMS_PROVIDER` | `log` (default): **development only**. Codes are not sent; they are written to the server log and `Backend/logs/sms-outbox.log`. `afromessage`: send through [AfroMessage](https://afromessage.com). |
| `AFROMESSAGE_TOKEN` | API token from the AfroMessage dashboard (required for `afromessage`) |
| `AFROMESSAGE_IDENTIFIER_ID`, `AFROMESSAGE_SENDER` | Optional sender identifier and approved sender name |
| `AFROMESSAGE_API_URL` | Optional; defaults to `https://api.afromessage.com/api/send` |

The AfroMessage integration has not been tested against a live account yet. Send one real reset code before relying on it in production.

## Backend gaps

Each gap below has a clearly separated on-device implementation, marked `BACKEND GAP` in the code.

| Gap | Current behaviour | Suggested backend addition |
|---|---|---|
| Notifications inbox | On-device inbox filled by the app: weather alerts, diagnosis results, new likes/comments on own posts | `GET /api/notifications`, `PATCH /api/notifications/:id/read`, `PATCH /api/notifications/read-all`, plus FCM push |
| Current weather, wind, hourly forecast | Calls Open-Meteo directly (keyless; the backend uses it too) | `GET /api/weather?farmId=` returning current, hourly and daily data |
| Diagnosis and chat history | Stored on the device, per user | Optional server-side history |
| Image disease detection | Uses the existing third-party maize classifier, as the previous app did. Maize only. | A backend photo endpoint (e.g. Gemini vision) supporting more crops |
| Structured medicine data | Parses the AI's free-text medication strings and always shows standard safety warnings | Return `{name, dosage, interval, preHarvestDays, warnings}` per medicine |
| Realtime | Not used (the backend never emits socket events); the app refreshes with pull-to-refresh | See backend issue 2 |

## Backend issues

**Fixed:**
- Change password always failed with `500 UserModel.hashPassword is not a function`. `user.service.js` now passes the plain password to `UserModel.update`, which hashes it, and rejects new passwords shorter than 6 characters.
- `/health/db` and `/health/ai` were registered after the 404 handler and never answered. They now live in `src/app.js`.
- Unknown routes answered `500`; they now answer `404`.
- AI prescriptions sometimes failed with "Failed to parse JSON from Gemini response". Gemini now runs in JSON mode.
- Production hardening (2026-10-09):
  - Business errors use `AppError` with a real status and `code` instead of HTTP 500.
  - Ownership is enforced: posts are deleted only by their author. Farm and recommendation endpoints use the signed-in user, not the `userId`/`farmerId` in the request. `GET /farm-locations/:userId` (farm GPS) was public.
  - The AI endpoints were public and unlimited; they now need sign-in and are rate limited. The prompt length is capped.
  - Brute-force limit on login.
  - Password changes and resets sign out other sessions.
  - Database errors no longer answer `401` (which signed users out).
  - Unexpected errors no longer reveal SQL messages.
  - In production the server refuses to start without a real `JWT_SECRET`.
  - Deleting a post or an account, or replacing a photo, deletes the uploaded file.
  - Web deletion requests (`/delete-account`) are stored in `account_deletion_requests`. Before, they were only logged, and the logger dropped the phone number in production.
  - Request fields are type-checked: mysql2 expands object parameters into SQL.
  - Profile updates no longer log request bodies.
  - The socket `authenticate` event takes a JWT instead of a bare user id.
  - The JSON body limit is 1 MB.
  - `/privacy` serves the privacy policy.
- Moderation and monitoring (2026-10-09):
  - Reporting, blocking, auto-hide, community bans and the admin page (see Moderation).
  - Error reports from the app, and the update policy (`/app/config`).
  - `/terms`.
- Fixed on 2026-10-09:
  - The web deletion form never worked: its inline script and `onclick` were blocked by the Content-Security-Policy (`script-src 'self'`). The script is now `public/delete-account.js`.
  - Dependency vulnerabilities, with `npm audit --omit=dev` now clean: multer 1 → 2, axios, express/body-parser, engine.io, follow-redirects, form-data.
  - `nodemon` moved to devDependencies; the placeholder package `socket-io` was removed.
  - Responses are gzip-compressed.

Still open:
1. **Message text is still sent.** Old app builds match on the English messages, so they are unchanged. New clients should use `error.code`.
2. **Socket events are never emitted.** `req.io` is attached in `index.js` after `app.js` mounted the routes and error handlers, so no route sees it.
3. **Rate limits are per process and in memory** (`src/middleware/rateLimit.middleware.js`). With several Passenger workers each counts separately. A shared store (e.g. MySQL or Redis) would make them exact. The existing per-IP limits on password reset (10 and 20 per 15 minutes) can block users who share a carrier IP.
4. **Image URLs are stored with the host that received the upload.** Posts and avatars uploaded on `abbabiyo-backend.abdulaki.com` still point there. The app loads every `/uploads/...` URL from the current backend (`lib/core/network/media_url.dart`), so old images reappear once the old server's `uploads/` folder is copied into the new deployment's `Backend/uploads/` (on 2026-10-05 those files returned 404 on the new host).
5. **The Gemini free tier is small.** The AI features share one daily request quota per model. When it is used up they answer `429` until it resets; enable billing on the API key for production use.
