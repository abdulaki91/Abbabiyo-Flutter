#!/bin/bash

# Abbabiyo Backend - Production Startup Script

echo "🚀 Starting Abbabiyo Backend in Production Mode..."

# Check if .env file exists
if [ ! -f .env ]; then
    echo "❌ Error: .env file not found!"
    echo "Please copy .env.production to .env and configure it."
    exit 1
fi

# Check if node_modules exists
if [ ! -d "node_modules" ]; then
    echo "📦 Installing dependencies..."
    npm install --production
fi

# Create required directories
echo "📁 Creating required directories..."
mkdir -p uploads logs
chmod 755 uploads logs

# Check if PM2 is installed
if ! command -v pm2 &> /dev/null; then
    echo "❌ PM2 is not installed!"
    echo "Install it with: npm install -g pm2"
    exit 1
fi

# Stop existing PM2 process if running
echo "🛑 Stopping existing process..."
pm2 stop abbabiyo-api 2>/dev/null || true

# Start with PM2
echo "▶️  Starting application with PM2..."
pm2 start ecosystem.config.cjs --env production

# Save PM2 process list
pm2 save

echo ""
echo "✅ Application started successfully!"
echo ""
echo "📊 Useful commands:"
echo "  pm2 status              - View application status"
echo "  pm2 logs abbabiyo-api   - View logs"
echo "  pm2 monit               - Monitor resources"
echo "  pm2 restart abbabiyo-api - Restart application"
echo "  pm2 stop abbabiyo-api   - Stop application"
echo ""
