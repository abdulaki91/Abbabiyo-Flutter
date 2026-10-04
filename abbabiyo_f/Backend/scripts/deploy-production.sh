#!/bin/bash

# Abbabiyo Backend Production Deployment Script
# This script automates the production deployment process

set -e  # Exit on any error

echo "🚀 Abbabiyo Backend Production Deployment"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    print_error "Please don't run this script as root"
    exit 1
fi

# Check if .env file exists
if [ ! -f ".env" ]; then
    print_error ".env file not found. Please create it from .env.production template"
    exit 1
fi

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    print_error "Node.js is not installed. Please install Node.js 18+"
    exit 1
fi

# Check if PM2 is installed
if ! command -v pm2 &> /dev/null; then
    print_warning "PM2 not found. Installing PM2..."
    sudo npm install -g pm2
    print_status "PM2 installed"
fi

# Install dependencies
print_status "Installing production dependencies..."
npm install --production

# Create required directories
print_status "Creating required directories..."
mkdir -p uploads logs
chmod 755 uploads logs

# Test database connection
print_status "Testing database connection..."
if node -e "require('./test-db-connection.js')" 2>/dev/null; then
    print_status "Database connection successful"
else
    print_error "Database connection failed. Please check your .env configuration"
    exit 1
fi

# Stop existing PM2 process if running
if pm2 list | grep -q "abbabiyo-api"; then
    print_status "Stopping existing PM2 process..."
    pm2 stop abbabiyo-api
    pm2 delete abbabiyo-api
fi

# Start application with PM2
print_status "Starting application with PM2..."
pm2 start ecosystem.config.cjs --env production

# Save PM2 process list
print_status "Saving PM2 process list..."
pm2 save

# Setup PM2 startup script (if not already done)
if ! systemctl is-enabled pm2-$(whoami) &> /dev/null; then
    print_status "Setting up PM2 startup script..."
    pm2 startup
    print_warning "Please run the command shown above to complete PM2 startup setup"
fi

# Check if application is running
sleep 5
if pm2 list | grep -q "online.*abbabiyo-api"; then
    print_status "Application started successfully"
else
    print_error "Application failed to start. Check logs with: pm2 logs abbabiyo-api"
    exit 1
fi

# Test health endpoint
print_status "Testing health endpoint..."
if curl -f http://localhost:6000/health &> /dev/null; then
    print_status "Health endpoint responding"
else
    print_warning "Health endpoint not responding. This might be normal if Nginx is not configured yet"
fi

# Display status
echo ""
echo "🎉 Deployment completed successfully!"
echo ""
echo "📊 Application Status:"
pm2 status

echo ""
echo "📝 Next Steps:"
echo "1. Configure Nginx reverse proxy"
echo "2. Setup SSL certificate with Let's Encrypt"
echo "3. Configure firewall (UFW)"
echo "4. Setup monitoring and alerting"
echo ""
echo "🔧 Useful Commands:"
echo "  View logs:    pm2 logs abbabiyo-api"
echo "  Restart app:  pm2 restart abbabiyo-api"
echo "  Monitor:      pm2 monit"
echo "  Stop app:     pm2 stop abbabiyo-api"
echo ""
echo "🌐 Health Check: http://localhost:6000/health"