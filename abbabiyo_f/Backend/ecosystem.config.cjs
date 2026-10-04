/**
 * PM2 Ecosystem Configuration
 * For production deployment with PM2 process manager
 *
 * Usage:
 * - Start: pm2 start ecosystem.config.cjs
 * - Stop: pm2 stop abbabiyo-api
 * - Restart: pm2 restart abbabiyo-api
 * - Logs: pm2 logs abbabiyo-api
 * - Monitor: pm2 monit
 */

module.exports = {
  apps: [
    {
      name: "abbabiyo-api",
      script: "./index.js",
      instances: "max", // Use all available CPU cores
      exec_mode: "cluster", // Enable cluster mode for load balancing
      watch: false, // Disable watch in production
      max_memory_restart: "500M", // Restart if memory exceeds 500MB
      env: {
        NODE_ENV: "development",
        PORT: 3000,
      },
      env_production: {
        NODE_ENV: "production",
        PORT: 3000,
      },
      error_file: "./logs/pm2-error.log",
      out_file: "./logs/pm2-out.log",
      log_date_format: "YYYY-MM-DD HH:mm:ss Z",
      merge_logs: true,
      autorestart: true,
      max_restarts: 10,
      min_uptime: "10s",
      listen_timeout: 3000,
      kill_timeout: 5000,
    },
  ],
};
