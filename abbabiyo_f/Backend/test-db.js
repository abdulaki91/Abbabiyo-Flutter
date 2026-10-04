import mysql from "mysql2/promise";
import dotenv from "dotenv";

dotenv.config();

async function testConnection() {
  console.log("🔍 Testing MySQL Connection...\n");
  console.log("Configuration:");
  console.log(`  Host: ${process.env.DB_HOST}`);
  console.log(`  Port: ${process.env.DB_PORT}`);
  console.log(`  User: ${process.env.DB_USER}`);
  console.log(`  Database: ${process.env.DB_NAME}`);
  console.log(
    `  Password: ${process.env.DB_PASSWORD ? "***" + process.env.DB_PASSWORD.slice(-4) : "NOT SET"}\n`,
  );

  try {
    console.log("⏳ Attempting to connect...");

    const connection = await mysql.createConnection({
      host: process.env.DB_HOST,
      port: process.env.DB_PORT || 3306,
      user: process.env.DB_USER,
      password: process.env.DB_PASSWORD,
      database: process.env.DB_NAME,
    });

    console.log("✅ Connection successful!\n");

    // Test query
    console.log("⏳ Testing query...");
    const [rows] = await connection.query("SELECT 1 + 1 AS result");
    console.log("✅ Query successful!");
    console.log(`   Result: ${rows[0].result}\n`);

    // Check database
    console.log("⏳ Checking database...");
    const [databases] = await connection.query("SHOW DATABASES LIKE ?", [
      process.env.DB_NAME,
    ]);
    if (databases.length > 0) {
      console.log(`✅ Database '${process.env.DB_NAME}' exists\n`);
    } else {
      console.log(`⚠️  Database '${process.env.DB_NAME}' does not exist\n`);
    }

    // Check tables
    console.log("⏳ Checking tables...");
    const [tables] = await connection.query("SHOW TABLES");
    if (tables.length > 0) {
      console.log(`✅ Found ${tables.length} tables:`);
      tables.forEach((table) => {
        console.log(`   - ${Object.values(table)[0]}`);
      });
    } else {
      console.log("⚠️  No tables found (will be created on server start)");
    }

    await connection.end();
    console.log("\n✅ All tests passed! Database connection is working.\n");
    process.exit(0);
  } catch (error) {
    console.error("\n❌ Connection failed!");
    console.error(`   Error: ${error.message}\n`);

    if (error.code === "ER_ACCESS_DENIED_ERROR") {
      console.log("💡 Fix: Grant database access to your user");
      console.log("   Run this SQL command as root:\n");
      console.log(
        `   GRANT ALL PRIVILEGES ON ${process.env.DB_NAME}.* TO '${process.env.DB_USER}'@'%' IDENTIFIED BY 'YOUR_PASSWORD';`,
      );
      console.log(`   FLUSH PRIVILEGES;\n`);
      console.log("   See FIX_DATABASE_ACCESS.md for detailed instructions\n");
    } else if (error.code === "ENOTFOUND") {
      console.log("💡 Fix: Check your DB_HOST in .env");
      console.log(`   Current: ${process.env.DB_HOST}`);
      console.log("   Make sure the hostname is correct and accessible\n");
    } else if (error.code === "ECONNREFUSED") {
      console.log("💡 Fix: MySQL server is not running or port is blocked");
      console.log(
        `   Check if MySQL is running on ${process.env.DB_HOST}:${process.env.DB_PORT}`,
      );
      console.log("   Check firewall rules\n");
    }

    process.exit(1);
  }
}

testConnection();
