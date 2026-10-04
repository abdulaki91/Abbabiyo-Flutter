# Abbabiyo Backend - Production Deployment Guide

## Prerequisites

- Node.js 18+ installed
- MySQL 8.0+ installed and running
- PM2 installed globally: `npm install -g pm2`
- Git installed

## Production Setup

### 1. Clone and Install

```bash
git clone <your-repo-url>
cd Backend
npm install --production
```

### 2. Environment Configuration

```bash
# Copy production environment template
cp .env.production .env

# Edit .env with your production values
nano .env
```

**Important Environment Variables:**

- `NODE_ENV=production`
- `DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` - Your MySQL credentials
- `JWT_SECRET` - Generate with: `node -e "console.log(require('crypto').randomBytes(64).toString('hex'))"`
- `GEMINI_API_KEY` - Your Google Gemini API key
- `CORS_ORIGIN` - Your frontend domain(s)

### 3. Database Setup

```bash
# Login to MySQL
mysql -u root -p

# Create production database
CREATE DATABASE abbabiyo_production CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

# Create database user (recommended)
CREATE USER 'abbabiyo_user'@'localhost' IDENTIFIED BY 'strong_password_here';
GRANT ALL PRIVILEGES ON abbabiyo_production.* TO 'abbabiyo_user'@'localhost';
FLUSH PRIVILEGES;
EXIT;

# Run migrations (if you have any)
# npm run migrate
```

### 4. Create Required Directories

```bash
mkdir -p uploads logs
chmod 755 uploads logs
```

### 5. Start with PM2

```bash
# Start the application
pm2 start ecosystem.config.cjs --env production

# Save PM2 process list
pm2 save

# Setup PM2 to start on system boot
pm2 startup
# Follow the instructions from the command output
```

## PM2 Commands

```bash
# View status
pm2 status

# View logs
pm2 logs abbabiyo-api

# Monitor resources
pm2 monit

# Restart application
pm2 restart abbabiyo-api

# Stop application
pm2 stop abbabiyo-api

# Delete from PM2
pm2 delete abbabiyo-api

# Reload (zero-downtime restart)
pm2 reload abbabiyo-api
```

## Nginx Configuration (Recommended)

Create `/etc/nginx/sites-available/abbabiyo-api`:

```nginx
server {
    listen 80;
    server_name api.yourdomain.com;

    # Rate limiting
    limit_req_zone $binary_remote_addr zone=api_limit:10m rate=10r/s;
    limit_req zone=api_limit burst=20 nodelay;

    # Increase upload size for images
    client_max_body_size 10M;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;

        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # WebSocket support
    location /socket.io/ {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }

    # Static files (uploads)
    location /uploads/ {
        alias /path/to/Backend/uploads/;
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
}
```

Enable the site:

```bash
sudo ln -s /etc/nginx/sites-available/abbabiyo-api /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

## SSL Certificate (Let's Encrypt)

```bash
# Install certbot
sudo apt install certbot python3-certbot-nginx

# Get certificate
sudo certbot --nginx -d api.yourdomain.com

# Auto-renewal is configured automatically
```

## Monitoring and Logs

### View Application Logs

```bash
# Real-time logs
pm2 logs abbabiyo-api --lines 100

# Error logs only
pm2 logs abbabiyo-api --err

# Log files location
ls -la logs/
```

### Monitor Performance

```bash
# PM2 monitoring
pm2 monit

# System resources
htop
```

## Backup Strategy

### Database Backup

```bash
# Create backup script
cat > /home/user/backup-db.sh << 'EOF'
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/home/user/backups"
mkdir -p $BACKUP_DIR
mysqldump -u abbabiyo_user -p'your_password' abbabiyo_production > $BACKUP_DIR/abbabiyo_$DATE.sql
# Keep only last 7 days
find $BACKUP_DIR -name "abbabiyo_*.sql" -mtime +7 -delete
EOF

chmod +x /home/user/backup-db.sh

# Add to crontab (daily at 2 AM)
crontab -e
# Add: 0 2 * * * /home/user/backup-db.sh
```

### Uploads Backup

```bash
# Backup uploads directory
tar -czf uploads_backup_$(date +%Y%m%d).tar.gz uploads/
```

## Updates and Deployment

```bash
# Pull latest changes
git pull origin main

# Install new dependencies
npm install --production

# Restart application (zero-downtime)
pm2 reload abbabiyo-api

# Or restart if reload doesn't work
pm2 restart abbabiyo-api
```

## Security Checklist

- [ ] Change all default passwords
- [ ] Use strong JWT_SECRET (64+ characters)
- [ ] Configure firewall (UFW)
- [ ] Enable SSL/TLS
- [ ] Set proper CORS_ORIGIN
- [ ] Regular security updates: `npm audit fix`
- [ ] Database user has minimal required permissions
- [ ] Uploads directory has proper permissions
- [ ] Rate limiting configured
- [ ] Environment variables secured (.env not in git)

## Firewall Configuration

```bash
# Allow SSH
sudo ufw allow 22/tcp

# Allow HTTP and HTTPS
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Allow MySQL only from localhost (if on same server)
# Or specific IP if database is remote
sudo ufw allow from 127.0.0.1 to any port 3306

# Enable firewall
sudo ufw enable
```

## Troubleshooting

### Application won't start

```bash
# Check logs
pm2 logs abbabiyo-api --err

# Check environment variables
pm2 env 0

# Test database connection
node -e "require('./src/config/database.js').connectDB()"
```

### High memory usage

```bash
# Check PM2 status
pm2 status

# Restart if needed
pm2 restart abbabiyo-api
```

### Database connection issues

```bash
# Test MySQL connection
mysql -u abbabiyo_user -p -h localhost abbabiyo_production

# Check MySQL status
sudo systemctl status mysql
```

## Performance Optimization

1. **Enable PM2 Cluster Mode** (already configured in ecosystem.config.cjs)
2. **Database Indexing**: Ensure proper indexes on frequently queried columns
3. **Caching**: Consider Redis for session/cache management
4. **CDN**: Use CDN for static assets (uploads)
5. **Compression**: Nginx gzip compression (add to nginx config)

## Support

For issues or questions:

- Check logs: `pm2 logs abbabiyo-api`
- Review error messages
- Check database connectivity
- Verify environment variables
