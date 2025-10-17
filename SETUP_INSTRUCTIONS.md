# Setup Instructions for Nurture Flutter App

## 🔑 Supabase Setup Required

Your Flutter app is running, but you need to configure Supabase credentials to enable authentication and data features.

## Step-by-Step Guide

### Option 1: Use Existing Supabase Project

If you already have a Supabase project:

1. **Go to Supabase Dashboard**
   - Visit: https://app.supabase.com
   - Sign in to your account

2. **Select Your Project**
   - Choose the project you want to use (or the one you used with the React app)

3. **Get Your Credentials**
   - Click on **Settings** (gear icon) in the sidebar
   - Click on **API** 
   - You'll see two important values:
     - **Project URL**: looks like `https://xxxxxxxxxxxxx.supabase.co`
     - **anon/public key**: a long JWT token starting with `eyJhbGci...`

4. **Update Flutter Config**
   - Open: `flutter_web/lib/config/supabase_config.dart`
   - Replace these lines:
     ```dart
     static const String supabaseUrl = 'https://your-project.supabase.co';
     static const String supabaseAnonKey = 'your-anon-key-here';
     ```
   - With your actual credentials:
     ```dart
     static const String supabaseUrl = 'https://xxxxxxxxxxxxx.supabase.co';
     static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
     ```

5. **Save and Hot Reload**
   - Save the file
   - The Flutter app will automatically hot reload
   - You can now use authentication and all features!

### Option 2: Create New Supabase Project

If you don't have a Supabase project yet:

1. **Create Account**
   - Go to: https://supabase.com
   - Click "Start your project"
   - Sign up with GitHub, email, etc.

2. **Create New Project**
   - Click "New Project"
   - Choose an organization (or create one)
   - Enter:
     - **Name**: Nurture (or any name)
     - **Database Password**: (save this somewhere safe)
     - **Region**: Choose closest to you
   - Click "Create new project"
   - Wait 2-3 minutes for setup

3. **Set Up Database Schema**
   - Go to **SQL Editor** in the sidebar
   - Click "New Query"
   - Copy the contents from: `project/supabase/migrations/20251012043954_create_nurture_spending_schema.sql`
   - Paste into the SQL editor
   - Click "Run" to create all tables

4. **Get Credentials**
   - Go to **Settings > API**
   - Copy the **Project URL** and **anon public key**

5. **Update Flutter Config**
   - Follow Step 4 from Option 1 above

## 🎯 What Works Without Supabase

Currently working (no credentials needed):
- ✅ App loads and displays UI
- ✅ Navigation between pages
- ✅ Form validation

Will work after Supabase setup:
- 🔐 User signup and login
- 💰 Adding and viewing transactions
- 📊 Dashboard with real data
- 🏆 EcoScore tracking
- 🎯 Challenges system

## 🚀 Verify It's Working

After configuring Supabase:

1. **Try Signing Up**
   - Click "Sign Up" on the welcome page
   - Enter name, email, password
   - Should create account successfully

2. **Check Supabase Dashboard**
   - Go to **Authentication > Users** in Supabase
   - You should see your new user!

3. **Try Adding a Transaction**
   - Log in
   - Click "Add Transaction"
   - Fill out the form
   - Should save successfully

## ❓ Troubleshooting

### "Missing Supabase environment variables"
- You haven't configured credentials yet
- Follow the steps above

### "Invalid API key"
- Double-check you copied the entire anon key
- Make sure there are no extra spaces
- The key should start with `eyJ`

### "Failed to connect"
- Check your internet connection
- Verify the Project URL is correct
- URL should be `https://` (not `http://`)

## 📝 Current Status

- ✅ Flutter Web app is running
- ✅ UI is fully built and functional
- ⏳ Waiting for Supabase credentials
- 🎯 Once configured, everything will work!

---

**Need Help?** 
- Supabase Docs: https://supabase.com/docs
- Flutter Supabase: https://supabase.com/docs/guides/getting-started/tutorials/with-flutter

