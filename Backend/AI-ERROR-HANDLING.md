# AI Error Handling

This document explains how AI-related errors are handled in the Abbabiyo application.

## Overview

The application now provides user-friendly error messages when AI services (Gemini) encounter issues, instead of showing technical error messages to users.

## Backend Error Codes

The backend services now throw structured error codes instead of raw error messages:

### Error Codes

| Code                     | Description                        | User-Friendly Message                                            |
| ------------------------ | ---------------------------------- | ---------------------------------------------------------------- |
| `AI_QUOTA_EXCEEDED`      | Daily API quota limit reached      | "Daily AI usage limit reached. Please try again tomorrow."       |
| `AI_SERVICE_UNAVAILABLE` | AI service temporarily unavailable | "AI service is temporarily unavailable. Please try again later." |
| `AI_CONFIG_ERROR`        | API key or configuration error     | "AI service configuration error. Please contact support."        |
| `AI_RATE_LIMITED`        | Too many requests in short time    | "Too many requests. Please wait a moment and try again."         |
| `AI_GENERAL_ERROR`       | Generic AI service error           | "AI service is currently unavailable. Please try again later."   |

## Backend Implementation

### Services Updated

1. **GeminiService** (`src/services/gemini.service.js`)
   - `askGemini()` method
   - `prescribeDisease()` method

2. **RecommendationService** (`src/services/recommendation.service.js`)
   - `getRecommendations()` method

### Error Detection

The services detect errors based on:

- HTTP status codes (429 for rate limiting, 404 for not found)
- Error message content (quota exceeded, API key issues)
- Gemini API specific error patterns

## Frontend Implementation

### Toast Utility Enhancement

The `showErrorToast` function in `src/utils/toast.ts` now:

- Detects AI error codes from backend
- Maps them to translated user-friendly messages
- Supports backward compatibility with legacy error messages

### Translation Keys

Added to all language files (`en.json`, `am.json`, `om.json`):

```json
{
  "ai_quota_exceeded": "Daily AI usage limit reached. Please try again tomorrow.",
  "ai_service_unavailable": "AI service is temporarily unavailable. Please try again later.",
  "ai_config_error": "AI service configuration error. Please contact support.",
  "ai_rate_limited": "Too many requests. Please wait a moment and try again.",
  "ai_general_error": "AI service is currently unavailable. Please try again later."
}
```

### Screens Updated

1. **AI Chat** (`app/(tabs)/ai-chat.tsx`) - Already using `showErrorToast`
2. **Disease Detection** (`app/(tabs)/disease.tsx`) - Updated to use `showErrorToast`
3. **Home/Recommendations** (`app/(tabs)/home.tsx`) - Already using `showErrorToast`

## Testing

Run the test script to verify error handling:

```bash
node test-ai-errors.js
```

## Benefits

1. **User Experience**: Users see helpful messages instead of technical errors
2. **Multilingual**: Error messages are translated to user's language
3. **Consistent**: All AI errors are handled uniformly across the app
4. **Maintainable**: Centralized error handling logic
5. **Backward Compatible**: Still handles legacy error formats

## Usage Examples

### Backend Service

```javascript
// Old way (raw error)
throw new Error("Daily API quota exceeded. Please try again tomorrow.");

// New way (structured error code)
throw new Error("AI_QUOTA_EXCEEDED");
```

### Frontend Handling

```javascript
// The showErrorToast function automatically handles both:
showErrorToast(error, "Fallback message");

// Will show translated message based on error code
```

## Future Enhancements

1. Add retry logic for rate-limited requests
2. Implement exponential backoff for quota exceeded errors
3. Add offline mode when AI services are unavailable
4. Cache AI responses to reduce API calls
