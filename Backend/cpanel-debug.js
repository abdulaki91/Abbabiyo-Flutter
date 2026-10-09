/**
 * cPanel Debugging Script
 * Run this via SSH to diagnose deployment issues
 * Usage: node cpanel-debug.js
 */

console.log("🔍 Abbabiyo Backend - cPanel Diagnostic Tool\n");
console.log("=".repeat(60));

// 1. Check Node.js version
console.log("\n1️⃣  Node.js Version:");
console.log("   Current:", process.version);
console.log("   Required: v18.0.0 or higher");
if (parseInt(process.version.slice(1)) < 18) {
  console.log("   ❌ Node.js version too old!");
} else {
  console.log("   ✅ Node.js version OK");
}

// 2. Check if .env file exists
console.log("\n2️⃣  Environment File:");
try {
  const fs = await import("fs");
  if (fs.existsSync(".env")) {
    console.log("   ✅ .env file exists");

    // Check if it's readable
    try {
      const envContent = fs.readFileSync(".env", "utf8");
      const lines = envContent
        .split("\n")
        .filter((line) => line.trim() && !line.startsWith("#"));
      console.log(`   ✅ .env file readable (${lines.length} variables)`);

      // Check critical variables
      const criticalVars = [
        "DB_HOST",
        "DB_USER",
        "DB_PASSWORD",
        "DB_NAME",
        "JWT_SECRET",
      ];
      const missingVars = criticalVars.filter(
        (v) => !envContent.includes(v + "="),
      );

      if (missingVars.length > 0) {
        console.log("   ⚠️  Missing variables:", missingVars.join(", "));
      } else {
        console.log("   ✅ All critical variables present");
      }
    } catch (err) {
      console.log("   ❌ Cannot read .env file:", err.message);
    }
  } else {
    console.log("   ❌ .env file NOT found!");
    console.log("   → Create .env file with your configuration");
  }
} catch (err) {
  console.log("   ❌ Error checking .env:", err.message);
}

// 3. Check required directories
console.log("\n3️⃣  Required Directories:");
try {
  const fs = await import("fs");
  const dirs = ["uploads", "logs", "src"];

  for (const dir of dirs) {
    if (fs.existsSync(dir)) {
      const stats = fs.statSync(dir);
      console.log(
        `   ✅ ${dir}/ exists (permissions: ${(stats.mode & parseInt("777", 8)).toString(8)})`,
      );
    } else {
      console.log(`   ❌ ${dir}/ NOT found!`);
    }
  }
} catch (err) {
  console.log("   ❌ Error checking directories:", err.message);
}

// 4. Check package.json
console.log("\n4️⃣  Package Configuration:");
try {
  const fs = await import("fs");
  if (fs.existsSync("package.json")) {
    const pkg = JSON.parse(fs.readFileSync("package.json", "utf8"));
    console.log("   ✅ package.json exists");
    console.log("   Name:", pkg.name);
    console.log("   Version:", pkg.version);
    console.log("   Type:", pkg.type || "commonjs");
    console.log("   Main:", pkg.main);

    if (pkg.type !== "module") {
      console.log("   ⚠️  Type should be 'module'");
    }
  } else {
    console.log("   ❌ package.json NOT found!");
  }
} catch (err) {
  console.log("   ❌ Error reading package.json:", err.message);
}

// 5. Check node_modules
console.log("\n5️⃣  Dependencies:");
try {
  const fs = await import("fs");
  if (fs.existsSync("node_modules")) {
    const modules = fs.readdirSync("node_modules").length;
    console.log(`   ✅ node_modules exists (${modules} packages)`);

    // Check critical dependencies
    const critical = ["express", "mysql2", "dotenv", "jsonwebtoken"];
    for (const dep of critical) {
      if (fs.existsSync(`node_modules/${dep}`)) {
        console.log(`   ✅ ${dep} installed`);
      } else {
        console.log(`   ❌ ${dep} NOT installed`);
      }
    }
  } else {
    console.log("   ❌ node_modules NOT found!");
    console.log("   → Run: npm install --production");
  }
} catch (err) {
  console.log("   ❌ Error checking node_modules:", err.message);
}

// 6. Test database connection
console.log("\n6️⃣  Database Connection:");
try {
  // Load environment variables
  const dotenv = await import("dotenv");
  dotenv.config();

  if (!process.env.DB_HOST) {
    console.log("   ❌ Database credentials not in environment");
    console.log("   → Check .env file");
  } else {
    console.log("   DB_HOST:", process.env.DB_HOST);
    console.log("   DB_USER:", process.env.DB_USER);
    console.log("   DB_NAME:", process.env.DB_NAME);
    console.log(
      "   DB_PASSWORD:",
      process.env.DB_PASSWORD
        ? "***" + process.env.DB_PASSWORD.slice(-4)
        : "NOT SET",
    );

    try {
      const mysql = await import("mysql2/promise");
      const connection = await mysql.createConnection({
        host: process.env.DB_HOST,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
        database: process.env.DB_NAME,
      });

      await connection.query("SELECT 1");
      console.log("   ✅ Database connection successful!");
      await connection.end();
    } catch (dbErr) {
      console.log("   ❌ Database connection failed:", dbErr.message);
      console.log("   → Check database credentials in .env");
      console.log("   → Verify database exists in cPanel");
      console.log("   → Check user has privileges");
    }
  }
} catch (err) {
  console.log("   ❌ Error testing database:", err.message);
}

// 7. Check main files
console.log("\n7️⃣  Application Files:");
try {
  const fs = await import("fs");
  const files = ["index.js", "src/app.js", "src/config/database.js"];

  for (const file of files) {
    if (fs.existsSync(file)) {
      console.log(`   ✅ ${file} exists`);
    } else {
      console.log(`   ❌ ${file} NOT found!`);
    }
  }
} catch (err) {
  console.log("   ❌ Error checking files:", err.message);
}

// 8. Try to load the app
console.log("\n8️⃣  Application Loading Test:");
try {
  console.log("   Attempting to load application...");

  // Load dotenv first
  const dotenv = await import("dotenv");
  dotenv.config();

  // Try to import the app
  const appModule = await import("./src/app.js");
  console.log("   ✅ Application loaded successfully!");

  // Check if app is an Express instance
  if (appModule.default) {
    console.log("   ✅ Express app exported correctly");
  } else {
    console.log("   ⚠️  App export might be incorrect");
  }
} catch (err) {
  console.log("   ❌ Failed to load application:", err.message);
  console.log("\n   Error details:");
  console.log("   ", err.stack);
}

// Summary
console.log("\n" + "=".repeat(60));
console.log("📊 Diagnostic Summary");
console.log("=".repeat(60));
console.log("\nIf you see ❌ errors above, fix them in order.");
console.log("\nCommon fixes:");
console.log("1. Create .env file with correct values");
console.log("2. Run: npm install --production");
console.log("3. Create uploads/ and logs/ directories");
console.log("4. Fix database credentials");
console.log("5. Restart application in cPanel Node.js App");
console.log("\nFor more help, check CPANEL-DEPLOYMENT.md");
console.log("=".repeat(60));

process.exit(0);
