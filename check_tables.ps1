# PowerShell script to check MySQL tables
Write-Host "🔍 Checking Nurture App MySQL Tables..." -ForegroundColor Green

# Check if MySQL is available
try {
    $result = mysql --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ MySQL is available" -ForegroundColor Green
    } else {
        Write-Host "❌ MySQL not found in PATH" -ForegroundColor Red
        Write-Host "Please install MySQL or add it to your PATH" -ForegroundColor Yellow
        exit 1
    }
} catch {
    Write-Host "❌ MySQL not found in PATH" -ForegroundColor Red
    Write-Host "Please install MySQL or add it to your PATH" -ForegroundColor Yellow
    exit 1
}

Write-Host "`n📊 Running table checks..." -ForegroundColor Cyan

# Run the SQL check
$sqlCommands = @"
USE nurture_app;

-- Show all tables
SELECT 'Tables in database:' as info;
SHOW TABLES;

-- Check users table
SELECT '\nUsers:' as info;
SELECT id, email, name, ecoscore, created_at FROM users;

-- Check categories table
SELECT '\nCategories:' as info;
SELECT * FROM categories;

-- Check challenges table (first 5)
SELECT '\nChallenges (first 5):' as info;
SELECT c.id, c.title, c.points, c.duration_days, cat.name as category 
FROM challenges c 
JOIN categories cat ON c.category_id = cat.id 
LIMIT 5;

-- Count records
SELECT '\nRecord Counts:' as info;
SELECT 'users' as table_name, COUNT(*) as count FROM users
UNION ALL
SELECT 'categories', COUNT(*) FROM categories
UNION ALL
SELECT 'challenges', COUNT(*) FROM challenges
UNION ALL
SELECT 'user_challenges', COUNT(*) FROM user_challenges;
"@

try {
    $sqlCommands | mysql -u root -p
    Write-Host "`n✅ Table check completed successfully!" -ForegroundColor Green
} catch {
    Write-Host "`n❌ Error running table check: $_" -ForegroundColor Red
    Write-Host "Make sure:" -ForegroundColor Yellow
    Write-Host "1. MySQL server is running" -ForegroundColor Yellow
    Write-Host "2. Database 'nurture_app' exists" -ForegroundColor Yellow
    Write-Host "3. You have the correct MySQL password" -ForegroundColor Yellow
}
