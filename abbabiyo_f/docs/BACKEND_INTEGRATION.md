# Backend integration

The app uses the existing backend in `Backend/` **unchanged**. REST base: `${API_BASE_URL}/api`.

- Responses use the envelope `{success, data, message?}`.
- Errors use `{success: false, error: {message}}`.
- Most business errors are sent as HTTP 500 with an English message. `ApiErrorMapper` (`lib/core/network/api_exception.dart`) turns these into error codes, and the UI shows localized text for them.

## Endpoint map

| Feature | Repository (API implementation) | Endpoints |
|---|---|---|
| Auth | `features/auth/data/auth_api_repository.dart` | `POST /auth/login`, `POST /auth/signup`, `GET /users/profile` (session check) |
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

## Backend gaps

Each gap below has a UI and a clearly separated mock or on-device implementation. Each is marked `BACKEND GAP` in the code.

| Gap | Current behaviour | Suggested backend addition |
|---|---|---|
| Forgot/reset password | Real mode shows "not available yet"; mock mode simulates the SMS code flow | `POST /api/auth/forgot-password {phoneNumber}` (sends SMS code); `POST /api/auth/reset-password {phoneNumber, code, newPassword}` |
| Notifications inbox | On-device inbox filled by the app: weather alerts, diagnosis results, new likes/comments on own posts | `GET /api/notifications`, `PATCH /api/notifications/:id/read`, `PATCH /api/notifications/read-all`, plus FCM push |
| Current weather, wind, hourly forecast | Calls Open-Meteo directly (keyless; the backend uses it too) | `GET /api/weather?farmId=` returning current, hourly and daily data |
| Diagnosis and chat history | Stored on the device, per user | Optional server-side history |
| Image disease detection | Uses the existing third-party maize classifier, as the previous app did. Maize only. | A backend photo endpoint (e.g. Gemini vision) supporting more crops |
| Structured medicine data | Parses the AI's free-text medication strings and always shows standard safety warnings | Return `{name, dosage, interval, preHarvestDays, warnings}` per medicine |
| Realtime | Not used (the backend never emits socket events); the app refreshes with pull-to-refresh | See backend issue 3 |

## Backend issues found (not changed: the backend is used as-is)

1. **Change password always fails.** `PUT /users/change-password` returns 500 `UserModel.hashPassword is not a function` once the current password is correct.
   - App behaviour: shows "temporarily unavailable".
   - Fix: in `user.service.js`, pass the plain password to `UserModel.update(userId, { password })`, which already hashes it. Don't hash it twice.
2. **Business errors use HTTP 500.** Validation, not-found and permission errors are all thrown as plain `Error`s. Returning 4xx with an `error.code` would let clients stop matching message text.
3. **Socket events are never emitted.** `req.io` is attached in `index.js` after `app.js` mounted the routes and error handlers. `/health/db` and `/health/ai` are unreachable for the same reason.
4. **Ownership and authorization are not enforced:**
   - `DELETE /posts/:id` has no ownership check. The app only offers delete to the post's author.
   - Farm-location and recommendation endpoints trust the `userId`/`farmerId` sent in the request body.
5. **Image URLs are absolute and built from the request host**, so changing the domain breaks old image links.
6. **Production host was down when checked.** On 2026-10-04, `https://abbabiyo-backend.abdulaki.com` returned a hosting 404 page.
