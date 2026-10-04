# Abbabiyo Backend - Production Guide

## Quick Start

### 1. Install PM2 (if not already installed)

```bash
npm install -g pm2
```

### 2. Configure Environment

```bash
# Copy production environment template
cp .env.production .env

# Edit with your production values
nano .env
```

### 3. Start Application

```bash
# Option 1: Using the startup script (Linux/Mac)
chmod +x start-production.sh
./start-production.sh

# Option 2: Using npm scripts
npm run pm2:start

# Option 3: Direct PM2 command
pm2 start ecosystem.config.cjs --env production
pm2 save
```

## Management Commands

```bash
# View status
npm run pm2:logs        # View logs
pm2 status              # View all processes

# Control
npm run pm2:restart     # Restart with downtime
npm run pm2:reload      # Zero-downtime restart
npm run pm2:stop        # Stop application

# Monitoring
npm run pm2:monit       # Real-time monitoring
pm2 logs abbabiyo-api   # View logs
```

## Environment Variables

Required variables in `.env`:

```env
NODE_ENV=production
PORT=3000
DB_HOST=your-db-host
DB_USER=your-db-user
DB_PASSWORD=your-db-password
DB_NAME=abbabiyo_production
JWT_SECRET=your-long-random-secret
GEMINI_API_KEY=your-gemini-key
CORS_ORIGIN=https://yourdomain.com
```

## Production Checklist

- [ ] Environment variables configured
- [ ] Database created and accessible
- [ ] JWT_SECRET is strong and unique
- [ ] CORS_ORIGIN set to your domain
- [ ] PM2 installed globally
- [ ] Firewall configured
- [ ] SSL certificate installed (if using HTTPS)
- [ ] Backup strategy in place

## Monitoring

### View Logs

```bash
# Real-time logs
pm2 logs abbabiyo-api

# Last 100 lines
pm2 logs abbabiyo-api --lines 100

# Error logs only
pm2 logs abbabiyo-api --err
```

### Performance Monitoring

```bash
# Interactive monitoring
pm2 monit

# Process details
pm2 show abbabiyo-api
```

## Updates

```bash
# Pull latest code
git pull origin main

# Install dependencies
npm install --production

# Reload application (zero-downtime)
pm2 reload abbabiyo-api
```

## Troubleshooting

### Application won't start

```bash
# Check logs
pm2 logs abbabiyo-api --err

# Check environment
pm2 env 0

# Restart
pm2 restart abbabiyo-api
```

### Database connection issues

```bash
# Test database connection
mysql -u your_user -p -h your_host your_database

# Check MySQL status
sudo systemctl status mysql
```

### High memory usage

```bash
# Check status
pm2 status

# Restart if needed
pm2 restart abbabiyo-api
```

## Security

1. **Never commit `.env` files**
2. **Use strong passwords** for database and JWT
3. **Keep dependencies updated**: `npm audit fix`
4. **Configure firewall** to allow only necessary ports
5. **Use HTTPS** in production
6. **Regular backups** of database and uploads

## Support

For detailed deployment instructions, see [DEPLOYMENT.md](./DEPLOYMENT.md)
