# Backend integration

The app talks to the Node.js backend in `Backend/`, hosted at `https://abbabiyobackflut.abdulaki.com`. REST base: `${API_BASE_URL}/api` (see the README to use a local backend). Health checks: `GET /health`, `/health/db`, `/health/ai`.

- Responses use the envelope `{success, data, message?}`.
- Errors use `{success: false, error: {message, code?}}`.
- Newer endpoints (password reset) send a stable `error.code`, and the app maps it directly. Older endpoints send most business errors as HTTP 500 with an English message only. For those, `ApiErrorMapper` (`lib/core/network/api_exception.dart`) derives the error from the status and the message text. The UI always shows localized text.

## Endpoint map

| Feature | Repository (API implementation) | Endpoints |
|---|---|---|
| Auth | `features/auth/data/auth_api_repository.dart` | `POST /auth/login`, `POST /auth/signup`, `GET /users/profile` (session check) |
| Password reset | `features/auth/data/auth_api_repository.dart` | `POST /auth/forgot-password`, `POST /auth/reset-password` (see below) |
| Profile | `features/profile/data/profile_api_repository.dart` | `PUT /users/profile` (JSON, or multipart with `profilePicture`), `PUT /users/change-password`, `DELETE /users/account` |
| Farms | `features/farms/data/farms_api_repository.dart` | `GET /farm-locations/:userId`, `POST /farm-locations`, `PUT /farm-locations/:id`, `DELETE /farm-locations/:userId/:id` |
| Recommendations | `features/home/data/recommendations_api_repository.dart` | `POST /recommendations` `{farmerId, farmId, language}` |
| Disease detection | `features/diagnosis/data/disease_detection_api_repository.dart` | classifier `POST {DISEASE_DETECTOR_URL}` (multipart `file`), then `POST /gemini/prescribe` `{detectedDisease, language}` |
| AI chat | `features/chat/data/chat_repository.dart` | `POST /gemini/ask` `{prompt, language}` |
| Community | `features/community/data/community_api_repository.dart` | `GET/POST /posts`, `GET/PUT/DELETE /posts/:id`, `GET /posts/author/me`, `POST /posts/:id/like`, `GET /comments/post/:id`, `POST /comments`, `PUT/DELETE /comments/:id` |
| Weather | `features/weather/data/weather_api_repository.dart` | Open-Meteo `GET /forecast` (see gaps) |

Request and response details, including every quirk the client handles, are documented next to each method.

The quirks the client handles:
- Post create returns the bare post, while other endpoints wrap it in `{post}`.
- Comment edits must include `postId`.
- `lat`/`lon` arrive as strings inside the profile.
- Prescription fields are not schema-validated.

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

Still open:
1. **Business errors use HTTP 500.** Validation, not-found and permission errors in the older endpoints are thrown as plain `Error`s. Throwing `AppError` (`src/utils/appError.js`) with a status and `code`, as the password reset does, would let clients stop matching message text.
2. **Socket events are never emitted.** `req.io` is attached in `index.js` after `app.js` mounted the routes and error handlers, so no route sees it.
3. **Ownership and authorization are not enforced:**
   - `DELETE /posts/:id` has no ownership check. The app only offers delete to the post's author.
   - Farm-location and recommendation endpoints trust the `userId`/`farmerId` sent in the request body.
4. **Sessions survive a password change.** JWTs issued before a reset or a password change stay valid until they expire (`JWT_EXPIRES_IN`, 10 days locally). A `passwordChangedAt` column checked in `auth.middleware.js` would sign out other devices.
5. **Image URLs are absolute and built from the request host**, so changing the domain breaks old image links.
6. **The Gemini free tier is small.** The AI features share one daily request quota per model. When it is used up they answer `429` until it resets; enable billing on the API key for production use.
