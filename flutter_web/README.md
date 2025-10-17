# Nurture - Flutter Web App

A sustainable spending tracker built with Flutter Web and Supabase.

## Features

- **User Authentication**: Sign up, login, and profile management
- **Transaction Tracking**: Track income and expenses in Indian Rupees (₹) with eco-impact scores
- **EcoScore System**: Earn points for sustainable spending choices
- **Challenges**: Complete sustainability challenges to boost your EcoScore
- **Dashboard**: View financial overview and sustainability metrics

## Getting Started

### Prerequisites

- Flutter SDK (3.35.5 or later)
- A Supabase account and project

### Installation

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Configure Supabase:**
   - Open `lib/config/supabase_config.dart`
   - Replace `YOUR_SUPABASE_URL` and `YOUR_SUPABASE_ANON_KEY` with your actual Supabase credentials
   - You can find these in your Supabase project settings under Settings > API

3. **Run the app:**
   ```bash
   flutter run -d chrome
   ```

## Project Structure

```
lib/
├── config/
│   └── supabase_config.dart    # Supabase configuration
├── constants/
│   └── categories.dart          # Transaction categories with eco-impact
├── models/
│   ├── profile.dart             # User profile model
│   ├── transaction.dart         # Transaction model
│   └── challenge.dart           # Challenge models
├── pages/
│   ├── welcome_page.dart        # Landing page
│   ├── login_page.dart          # Login page
│   ├── signup_page.dart         # Signup page
│   ├── dashboard_page.dart      # Main dashboard
│   └── add_transaction_page.dart # Add transaction form
├── providers/
│   └── auth_provider.dart       # Authentication state management
└── main.dart                     # App entry point
```

## Database Setup

Run the SQL migration in your Supabase project:
See `../project/supabase/migrations/` for the database schema.

## Tech Stack

- **Frontend**: Flutter Web
- **Backend**: Supabase (PostgreSQL)
- **State Management**: Provider
- **Authentication**: Supabase Auth

## Building for Production

```bash
flutter build web
```

The build output will be in the `build/web` directory.

## License

MIT License
