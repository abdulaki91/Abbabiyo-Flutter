# Abbabiyo Backend - MySQL + ESM

Modern Node.js backend for the Abbabiyo mobile application, built with Express, MySQL, and Socket.io.

## 🚀 Features

- **RESTful API** - Complete CRUD operations for users, posts, comments, and farm locations
- **Real-time Updates** - WebSocket integration with room-based events
- **AI Integration** - Gemini AI for agricultural advice and disease detection
- **Weather Recommendations** - Location-based farming recommendations
- **Authentication** - JWT-based authentication with bcrypt password hashing
- **File Upload** - Image upload for posts and profile pictures
- **Security** - Rate limiting, CORS, Helmet, input validation
- **Modern Architecture** - Clean separation of concerns with services layer

## 📋 Prerequisites

- Node.js v18 or higher
- MySQL v8 or higher
- npm or yarn

## 🛠️ Installation

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd Backend
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Create MySQL database**

   ```sql
   CREATE DATABASE abbabiyo CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```

4. **Configure environment variables**

   ```bash
   cp .env.example .env
   ```

   Edit `.env` with your configuration:

   ```env
   PORT=3000
   NODE_ENV=development

   DB_HOST=localhost
   DB_PORT=3306
   DB_USER=root
   DB_PASSWORD=your_password
   DB_NAME=abbabiyo

   JWT_SECRET=your-secret-key-change-in-production
   JWT_EXPIRES_IN=7d

   GEMINI_API_KEY=your-gemini-api-key

   CORS_ORIGIN=*
   ```

5. **Start the server**

   ```bash
   npm start
   ```

   For development with auto-reload:

   ```bash
   npm run dev
   ```

## 📁 Project Structure

```
Backend/
├── src/
│   ├── config/          # Configuration (database, constants)
│   ├── models/          # Database queries
│   ├── services/        # Business logic
│   ├── controllers/     # HTTP request handlers
│   ├── middleware/      # Express middleware
│   ├── routes/          # API routes
│   ├── events/          # WebSocket events
│   ├── utils/           # Utility functions
│   └── app.js           # Express app setup
├── uploads/             # File uploads directory
├── index.js             # Server entry point
└── package.json         # Dependencies and scripts
```

## 🔌 API Endpoints

### Authentication

- `POST /api/auth/signup` - Register new user
- `POST /api/auth/login` - Login user

### Users

- `GET /api/users/profile` - Get user profile (auth required)
- `PUT /api/users/profile` - Update profile (auth required)
- `POST /api/users/push-token` - Update push notification token (auth required)

### Posts

- `POST /api/posts` - Create post (auth required)
- `GET /api/posts` - Get all posts
- `GET /api/posts/:postId` - Get post by ID
- `GET /api/posts/author/me` - Get my posts (auth required)
- `PUT /api/posts/:postId` - Update post (auth required)
- `DELETE /api/posts/:postId` - Delete post (auth required)
- `POST /api/posts/:postId/like` - Toggle like (auth required)

### Comments

- `POST /api/comments` - Create comment (auth required)
- `GET /api/comments/post/:postId` - Get comments for post
- `GET /api/comments/author/me` - Get my comments (auth required)
- `DELETE /api/comments/:commentId` - Delete comment (auth required)

### Farm Locations

- `POST /api/farm-locations` - Add farm location (auth required)
- `GET /api/farm-locations/:userId` - Get user's farm locations
- `PUT /api/farm-locations/:farmLocationId` - Update farm location (auth required)
- `DELETE /api/farm-locations/:userId/:farmLocationId` - Delete farm location (auth required)

### AI Features

- `POST /api/gemini/ask` - Ask AI a question
- `POST /api/gemini/prescribe` - Get disease prescription
- `POST /api/recommendations` - Get farming recommendations (auth required)

### Health Checks

- `GET /health` - Server health check
- `GET /health/db` - Database health check

## 🔐 Authentication

All protected endpoints require a JWT token in the Authorization header:

```
Authorization: Bearer <your-jwt-token>
```

Get a token by signing up or logging in.

## 🌐 WebSocket Events

Connect to the WebSocket server:

```javascript
import io from "socket.io-client";

const socket = io("http://localhost:3000");
```

### Events You Can Listen To:

- `newPost` - New post created
- `postUpdated` - Post updated
- `postDeleted` - Post deleted
- `newLike` - Post liked/unliked
- `newComment` - New comment added
- `commentDeleted` - Comment deleted
- `newFarm` - Farm location added
- `farmUpdated` - Farm location updated
- `farmDeleted` - Farm location deleted
- `userUpdated` - User profile updated

### Events You Can Emit:

- `joinPost` - Join a post room to receive updates
- `leavePost` - Leave a post room

## 🏗️ Architecture

### Layers

1. **Routes** - Define API endpoints and apply middleware
2. **Controllers** - Handle HTTP requests/responses
3. **Services** - Contain business logic
4. **Models** - Execute database queries
5. **Events** - Handle WebSocket events

### Design Principles

- **Separation of Concerns** - Each layer has a single responsibility
- **Dependency Injection** - Services receive dependencies
- **Error Handling** - Centralized error handling with asyncHandler
- **Standardized Responses** - Consistent API response format
- **Security First** - Multiple layers of security

## 🔒 Security Features

- **JWT Authentication** - Secure token-based authentication
- **Password Hashing** - bcrypt with salt rounds
- **Rate Limiting** - Prevent abuse and DDoS attacks
- **Input Validation** - Validate all user inputs
- **SQL Injection Protection** - Parameterized queries
- **CORS** - Configurable cross-origin resource sharing
- **Helmet** - Security headers
- **File Upload Limits** - Size and type restrictions

## 🧪 Testing

Test the server health:

```bash
curl http://localhost:3000/health
```

Test database connection:

```bash
curl http://localhost:3000/health/db
```

Example signup request:

```bash
curl -X POST http://localhost:3000/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "phoneNumber": "0912345678",
    "password": "password123",
    "location": {
      "region": "Oromia",
      "zone": "East Shewa",
      "woreda": "Adama"
    }
  }'
```

## 📚 Documentation

- **ARCHITECTURE.md** - Detailed architecture overview
- **MIGRATION_STATUS.md** - Migration details and API documentation
- **QUICK_START.md** - Quick setup guide
- **FINAL_CHECKLIST.md** - Complete testing checklist
- **CLEANUP_SUMMARY.md** - Migration cleanup details

## 🚀 Production Deployment

### Environment Setup

1. Set `NODE_ENV=production`
2. Use a strong `JWT_SECRET`
3. Configure proper `CORS_ORIGIN`
4. Set up SSL/HTTPS
5. Use environment-specific database credentials

### Process Manager (PM2)

```bash
npm install -g pm2
pm2 start index.js --name abbabiyo-backend
pm2 save
pm2 startup
```

### Database

- Set up regular backups
- Configure proper user permissions
- Enable slow query logging
- Monitor connection pool usage

### Monitoring

- Set up error logging (e.g., Sentry)
- Monitor server metrics
- Set up alerts for critical errors
- Track API response times

## 🐛 Troubleshooting

### Database Connection Error

- Verify MySQL is running
- Check database credentials in `.env`
- Ensure database exists
- Check firewall settings

### Port Already in Use

- Change `PORT` in `.env`
- Or kill the process: `lsof -ti:3000 | xargs kill`

### JWT Token Invalid

- Check `JWT_SECRET` matches between signup and login
- Token expires after 7 days by default
- Ensure token is sent in Authorization header

### File Upload Fails

- Check `uploads/` directory exists and is writable
- Verify file size is under 5MB
- Ensure file type is allowed (jpeg, jpg, png, gif)

## 📝 License

ISC

## 👨‍💻 Author

Abdulaki Mustefa

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a pull request

## 📞 Support

For issues or questions:

- Check the documentation files
- Review the FINAL_CHECKLIST.md
- Open an issue on GitHub

---

**Built with ❤️ for Ethiopian farmers**
