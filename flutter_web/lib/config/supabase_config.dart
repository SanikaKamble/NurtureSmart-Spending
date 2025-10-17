import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // DEMO MODE - Set to true to run without Supabase
  static const bool demoMode = true;
  
  // Your actual Supabase credentials (replace these when ready)
  static const String supabaseUrl = 'https://your-project.supabase.co';
  static const String supabaseAnonKey = 'your-anon-key-here';

  static Future<void> initialize() async {
    if (demoMode) {
      print('🎭 Running in DEMO MODE - Supabase disabled');
      return;
    }
    
    if (supabaseUrl.contains('your-project') || supabaseAnonKey.contains('your-anon-key')) {
      print('⚠️  Using placeholder credentials - switching to demo mode');
      return;
    }
    
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
    } catch (e) {
      print('❌ Supabase initialization failed: $e');
      print('🎭 Falling back to demo mode');
    }
  }

  static SupabaseClient? get client {
    if (demoMode || supabaseUrl.contains('your-project')) {
      return null;
    }
    try {
      return Supabase.instance.client;
    } catch (e) {
      return null;
    }
  }
}