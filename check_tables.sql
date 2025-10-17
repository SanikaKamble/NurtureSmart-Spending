-- Quick check script for Nurture app tables
-- Run this with: mysql -u root -p < check_tables.sql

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

-- Check user challenges table
SELECT '\nUser Challenges:' as info;
SELECT uc.id, u.name, c.title, uc.status, uc.progress, uc.target 
FROM user_challenges uc 
JOIN users u ON uc.user_id = u.id 
JOIN challenges c ON uc.challenge_id = c.id;

-- Count records
SELECT '\nRecord Counts:' as info;
SELECT 'users' as table_name, COUNT(*) as count FROM users
UNION ALL
SELECT 'categories', COUNT(*) FROM categories
UNION ALL
SELECT 'challenges', COUNT(*) FROM challenges
UNION ALL
SELECT 'user_challenges', COUNT(*) FROM user_challenges;
