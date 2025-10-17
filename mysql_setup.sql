-- MySQL Database Setup for Nurture App
-- Run this script to create the database and tables

CREATE DATABASE IF NOT EXISTS nurture_app;
USE nurture_app;

-- 1. Users table - Stores user accounts and basic info
CREATE TABLE IF NOT EXISTS users (
    id VARCHAR(36) PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    name VARCHAR(100) NOT NULL,
    ecoscore INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email)
);

-- 2. Categories table - Stores challenge categories
CREATE TABLE IF NOT EXISTS categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL,
    display_name VARCHAR(100) NOT NULL,
    icon VARCHAR(10) NOT NULL,
    color VARCHAR(7) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Challenges table - Stores all challenges
CREATE TABLE IF NOT EXISTS challenges (
    id VARCHAR(36) PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    category_id INT NOT NULL,
    points INT NOT NULL,
    duration_days INT NOT NULL,
    target_value INT DEFAULT 1,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE,
    INDEX idx_category (category_id),
    INDEX idx_active (is_active)
);

-- 4. User Challenges table - Tracks user progress on challenges
CREATE TABLE IF NOT EXISTS user_challenges (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    challenge_id VARCHAR(36) NOT NULL,
    status ENUM('active', 'completed', 'failed') DEFAULT 'active',
    progress INT DEFAULT 0,
    target INT NOT NULL,
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (challenge_id) REFERENCES challenges(id) ON DELETE CASCADE,
    INDEX idx_user (user_id),
    INDEX idx_challenge (challenge_id),
    INDEX idx_status (status),
    UNIQUE KEY unique_user_challenge (user_id, challenge_id, status)
);

-- 5. Challenge Progress Log table - Logs every progress update
CREATE TABLE IF NOT EXISTS challenge_progress_log (
    id VARCHAR(36) PRIMARY KEY,
    user_challenge_id VARCHAR(36) NOT NULL,
    old_progress INT NOT NULL,
    new_progress INT NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_challenge_id) REFERENCES user_challenges(id) ON DELETE CASCADE,
    INDEX idx_user_challenge (user_challenge_id),
    INDEX idx_updated_at (updated_at)
);

-- Transactions table for income and expenses
CREATE TABLE IF NOT EXISTS transactions (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    type ENUM('income', 'expense') NOT NULL,
    category VARCHAR(100) NOT NULL,
    description TEXT,
    date DATE NOT NULL,
    eco_impact DECIMAL(10,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_date (date),
    INDEX idx_type (type)
);

-- Insert default categories
INSERT INTO categories (name, display_name, icon, color) VALUES
('daily', 'Daily Challenges', '📅', '#3B82F6'),
('weekly', 'Weekly Challenges', '🌿', '#10B981'),
('monthly', 'Monthly Challenges', '🌍', '#8B5CF6'),
('milestone', 'Milestone Challenges', '🎖️', '#F59E0B')
ON DUPLICATE KEY UPDATE 
display_name = VALUES(display_name),
icon = VALUES(icon),
color = VALUES(color);

-- Insert default challenges
INSERT INTO challenges (id, title, description, category_id, points, duration_days, target_value) VALUES
-- Daily Challenges
('daily-1', 'Go Paperless', 'Avoid printed receipts or notes', 1, 5, 1, 1),
('daily-2', 'Reusable Water Bottle', 'Carry a reusable water bottle', 1, 5, 1, 1),
('daily-3', 'Eco-Friendly Purchase', 'Log one eco-friendly purchase', 1, 5, 1, 1),
('daily-4', 'Energy Conscious', 'Turn off unnecessary lights/appliances', 1, 5, 1, 1),
('daily-5', 'Active Commute', 'Walk or cycle instead of using a vehicle', 1, 5, 1, 1),

-- Weekly Challenges
('weekly-1', 'Public Transport Week', 'Use public transport at least 5 times this week', 2, 20, 7, 5),
('weekly-2', 'No Plastic Bags', 'Avoid plastic bags for all purchases', 2, 15, 7, 7),
('weekly-3', 'Eco Expense Tracker', 'Track at least 3 eco-friendly expenses', 2, 15, 7, 3),
('weekly-4', 'Reuse & Recycle', 'Reuse or recycle 3 items', 2, 15, 7, 3),
('weekly-5', 'Vegetarian Days', 'Go vegetarian for 3 days', 2, 20, 7, 3),

-- Monthly Challenges
('monthly-1', 'Zero Waste Month', 'Maintain zero waste for the month', 3, 100, 30, 30),
('monthly-2', 'Plastic-Free Shopping', 'Shop without plastic packaging', 3, 80, 30, 30),
('monthly-3', 'Public Transport Champion', 'Use public transport for 50% of trips', 3, 75, 30, 15),
('monthly-4', 'Reusable Everything', 'Use only reusable cups, bottles, and bags', 3, 70, 30, 30),
('monthly-5', 'Local & Sustainable', 'Buy from local or sustainable vendors', 3, 85, 30, 30),

-- Milestone Challenges
('milestone-1', 'Eco Streak', 'Complete 7 daily challenges in a row', 4, 50, 365, 7),
('milestone-2', 'Green Champion', 'Complete 5 weekly challenges consecutively', 4, 75, 365, 5),
('milestone-3', 'Waste Warrior', 'Finish all recycling challenges in a month', 4, 100, 365, 4),
('milestone-4', 'Conscious Consumer', 'Achieve an EcoScore above 80', 4, 120, 365, 80),
('milestone-5', 'Sustainability Hero', 'Complete 25 challenges overall', 4, 150, 365, 25)
ON DUPLICATE KEY UPDATE 
title = VALUES(title),
description = VALUES(description),
points = VALUES(points),
duration_days = VALUES(duration_days),
target_value = VALUES(target_value);

-- Create a demo user (password: demo123)
INSERT INTO users (id, email, password_hash, name, ecoscore) VALUES
('demo-user-login', 'demo@nurture.app', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Demo User', 85)
ON DUPLICATE KEY UPDATE 
name = VALUES(name),
ecoscore = VALUES(ecoscore);

-- Create some demo user challenges
INSERT INTO user_challenges (id, user_id, challenge_id, status, progress, target, started_at, completed_at) VALUES
('demo-uc-1', 'demo-user-login', 'daily-1', 'completed', 1, 1, '2024-01-01 10:00:00', '2024-01-01 18:00:00'),
('demo-uc-2', 'demo-user-login', 'daily-2', 'completed', 1, 1, '2024-01-02 10:00:00', '2024-01-02 19:00:00'),
('demo-uc-3', 'demo-user-login', 'weekly-1', 'active', 3, 5, '2024-01-15 10:00:00', NULL),
('demo-uc-4', 'demo-user-login', 'monthly-1', 'active', 15, 30, '2024-01-01 10:00:00', NULL)
ON DUPLICATE KEY UPDATE 
progress = VALUES(progress),
status = VALUES(status),
completed_at = VALUES(completed_at);

-- Show created tables
SHOW TABLES;

-- Show sample data
SELECT 'Users:' as info;
SELECT id, email, name, ecoscore FROM users LIMIT 3;

SELECT 'Categories:' as info;
SELECT * FROM categories;

SELECT 'Challenges:' as info;
SELECT c.id, c.title, c.points, cat.display_name FROM challenges c 
JOIN categories cat ON c.category_id = cat.id LIMIT 5;

SELECT 'User Challenges:' as info;
SELECT uc.id, u.name, c.title, uc.status, uc.progress, uc.target 
FROM user_challenges uc 
JOIN users u ON uc.user_id = u.id 
JOIN challenges c ON uc.challenge_id = c.id LIMIT 5;
