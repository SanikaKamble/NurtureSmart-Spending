# MySQL Database Setup Guide

This guide will help you set up MySQL database for the Nurture app.

## Prerequisites

1. **MySQL Server** installed and running
2. **Node.js** (v14 or higher) installed
3. **npm** package manager

## Step 1: Database Setup

1. **Connect to MySQL:**
   ```bash
   mysql -u root -p
   ```

2. **Create Database and Tables:**
   ```bash
   mysql -u root -p < mysql_setup.sql
   ```

3. **Verify Setup:**
   ```bash
   mysql -u root -p nurture_app
   ```
   ```sql
   SHOW TABLES;
   SELECT * FROM categories;
   SELECT COUNT(*) FROM challenges;
   ```

## Step 2: Backend API Setup

1. **Navigate to backend directory:**
   ```bash
   cd backend
   ```

2. **Install dependencies:**
   ```bash
   npm install
   ```

3. **Configure environment:**
   ```bash
   cp env.example .env
   ```
   Edit `.env` file with your MySQL credentials:
   ```
   DB_HOST=localhost
   DB_USER=root
   DB_PASSWORD=your_mysql_password
   DB_NAME=nurture_app
   DB_PORT=3306
   PORT=3000
   ```

4. **Start the backend server:**
   ```bash
   npm run dev
   ```

5. **Test the API:**
   Open browser: `http://localhost:3000/api/health`
   Should return: `{"status":"OK","message":"Nurture API is running"}`

## Step 3: Flutter App Configuration

1. **Install Flutter dependencies:**
   ```bash
   cd flutter_web
   flutter pub get
   ```

2. **Update MySQL config** (if needed):
   Edit `flutter_web/lib/config/mysql_config.dart`
   ```dart
   static const String baseUrl = 'http://localhost:3000/api';
   ```

3. **Run Flutter app:**
   ```bash
   flutter run -d chrome
   ```

## Database Schema

### Tables Created:

1. **users** - User accounts and profiles
2. **categories** - Challenge categories (daily, weekly, monthly, milestone)
3. **challenges** - All available challenges
4. **user_challenges** - User progress on challenges
5. **challenge_progress_log** - Progress tracking for analytics
6. **transactions** - User financial transactions (for future use)

### Sample Data Included:

- **5 Daily Challenges** (5 points each)
- **5 Weekly Challenges** (15-20 points each)
- **5 Monthly Challenges** (70-100 points each)
- **5 Milestone Challenges** (50-150 points each)
- **Demo User**: email: `demo@nurture.app`, password: `demo123`

## API Endpoints

### Users
- `POST /api/users` - Create user
- `GET /api/users/email/:email` - Get user by email
- `GET /api/users/:id` - Get user by ID
- `PUT /api/users/:id/ecoscore` - Update user ecoscore

### Challenges
- `GET /api/challenges` - Get all challenges
- `GET /api/challenges/:id` - Get challenge by ID
- `GET /api/challenges/category/:category` - Get challenges by category

### User Challenges
- `GET /api/user-challenges/user/:userId` - Get user's challenges
- `POST /api/user-challenges` - Start a challenge
- `PUT /api/user-challenges/:id/progress` - Update progress
- `PUT /api/user-challenges/:id/complete` - Complete challenge

### Categories
- `GET /api/categories` - Get all categories

### Transactions (Future)
- `POST /api/transactions` - Create transaction
- `GET /api/transactions/user/:userId` - Get user transactions

## Testing the Integration

1. **Sign up** with a new account
2. **Sign in** with the created account
3. **Go to Challenges** tab
4. **Start a challenge** - should save to MySQL
5. **Update progress** - should update in MySQL
6. **Complete challenge** - should mark as completed and update ecoscore

## Troubleshooting

### Database Connection Issues
- Check MySQL server is running: `sudo systemctl status mysql`
- Verify credentials in `.env` file
- Test connection: `mysql -u root -p`

### API Issues
- Check backend server is running on port 3000
- Verify CORS is enabled in server.js
- Check browser console for API errors

### Flutter Issues
- Run `flutter pub get` to install new dependencies
- Check `mysql_config.dart` has correct baseUrl
- Verify HTTP requests are working in browser dev tools

## Security Notes

- Change default MySQL root password
- Use environment variables for sensitive data
- Implement proper authentication in production
- Add rate limiting and input validation
- Use HTTPS in production

## Production Deployment

For production deployment:

1. Use a managed MySQL service (AWS RDS, Google Cloud SQL, etc.)
2. Set up proper environment variables
3. Use PM2 or similar for process management
4. Enable HTTPS
5. Set up proper logging and monitoring
6. Implement backup strategies
