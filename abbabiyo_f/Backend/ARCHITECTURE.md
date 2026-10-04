# Backend Architecture - Best Practices

## Project Structure

```
Backend/
├── src/
│   ├── config/           # Configuration files
│   │   ├── database.js   # Database connection & setup
│   │   ├── env.js        # Environment variables
│   │   └── constants.js  # App constants
│   │
│   ├── models/           # Database models (query methods)
│   │   ├── user.model.js
│   │   ├── post.model.js
│   │   ├── comment.model.js
│   │   └── farmLocation.model.js
│   │
│   ├── controllers/      # Request handlers
│   │   ├── auth.controller.js
│   │   ├── user.controller.js
│   │   ├── post.controller.js
│   │   ├── comment.controller.js
│   │   ├── farmLocation.controller.js
│   │   ├── gemini.controller.js
│   │   └── recommendation.controller.js
│   │
│   ├── services/         # Business logic (NEW)
│   │   ├── auth.service.js
│   │   ├── post.service.js
│   │   ├── comment.service.js
│   │   ├── farmLocation.service.js
│   │   ├── gemini.service.js
│   │   └── recommendation.service.js
│   │
│   ├── middleware/       # Express middleware
│   │   ├── auth.middleware.js
│   │   ├── error.middleware.js
│   │   ├── upload.middleware.js
│   │   └── validation.middleware.js
│   │
│   ├── routes/           # API routes
│   │   ├── index.js      # Route aggregator
│   │   ├── auth.routes.js
│   │   ├── user.routes.js
│   │   ├── post.routes.js
│   │   ├── comment.routes.js
│   │   ├── farmLocation.routes.js
│   │   ├── gemini.routes.js
│   │   └── recommendation.routes.js
│   │
│   ├── utils/            # Utility functions
│   │   ├── logger.js
│   │   ├── response.js
│   │   └── asyncHandler.js
│   │
│   ├── events/           # WebSocket events (NEW)
│   │   ├── socket.js     # Socket.io setup
│   │   └── handlers/     # Event handlers
│   │       ├── post.events.js
│   │       ├── comment.events.js
│   │       └── farm.events.js
│   │
│   └── app.js            # Express app setup
│
├── uploads/              # File uploads
├── .env                  # Environment variables
├── .env.example
├── package.json
└── server.js             # Entry point

```

## Design Principles

### 1. Separation of Concerns

- **Controllers**: Handle HTTP requests/responses only
- **Services**: Contain business logic
- **Models**: Database queries only
- **Events**: WebSocket logic separated

### 2. Single Responsibility

- Each file has one clear purpose
- Functions do one thing well

### 3. Dependency Injection

- Services receive dependencies
- Easy to test and mock

### 4. Error Handling

- Centralized error handling
- Async error wrapper
- Consistent error responses

### 5. WebSocket Best Practices

- Separate from HTTP logic
- Event-based architecture
- Room management for targeted updates
- Emit only to relevant clients

## WebSocket Strategy

### When to Use WebSocket:

- ✅ Real-time post updates (new posts)
- ✅ Real-time comment updates
- ✅ Real-time like updates
- ✅ Farm location updates
- ❌ NOT for authentication
- ❌ NOT for file uploads
- ❌ NOT for initial data fetching

### WebSocket Flow:

1. Client connects → joins user room
2. Client views post → joins post room
3. Action occurs → emit to specific room
4. Clients in room receive update

## API Response Format

### Success Response:

```json
{
  "success": true,
  "data": { ... },
  "message": "Optional message"
}
```

### Error Response:

```json
{
  "success": false,
  "error": {
    "message": "Error message",
    "code": "ERROR_CODE",
    "details": []
  }
}
```

## Security Best Practices

1. **Input Validation**: All inputs validated
2. **SQL Injection**: Parameterized queries
3. **Authentication**: JWT tokens
4. **Rate Limiting**: Per endpoint
5. **CORS**: Whitelist origins
6. **Helmet**: Security headers
7. **File Upload**: Size & type limits

## Performance Optimizations

1. **Connection Pooling**: MySQL pool
2. **Caching**: (Future: Redis)
3. **Pagination**: All list endpoints
4. **Indexes**: On foreign keys & search fields
5. **Lazy Loading**: Load related data on demand
