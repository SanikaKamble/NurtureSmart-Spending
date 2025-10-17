import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../services/database_service.dart';
import '../models/profile.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  Profile? _profile;
  bool _loading = true;

  User? get user => _user;
  Profile? get profile => _profile;
  bool get loading => _loading;

  AuthProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    if (SupabaseConfig.demoMode || SupabaseConfig.client == null) {
      // Demo mode - start with no user (show welcome/login page)
      _user = null;
      _profile = null;
      _loading = false;
      notifyListeners();
      return;
    }

    final session = SupabaseConfig.client!.auth.currentSession;
    _user = session?.user;
    
    if (_user != null) {
      await _fetchProfile(_user!.id);
    }
    
    _loading = false;
    notifyListeners();

    // Listen to auth state changes
    SupabaseConfig.client!.auth.onAuthStateChange.listen((data) async {
      _user = data.session?.user;
      
      if (_user != null) {
        await _fetchProfile(_user!.id);
      } else {
        _profile = null;
      }
      
      notifyListeners();
    });
  }

  Future<void> _fetchProfile(String userId) async {
    if (SupabaseConfig.client == null) return;
    
    try {
      final response = await SupabaseConfig.client!
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response != null) {
        _profile = Profile.fromJson(response);
      }
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    }
  }

  Future<String?> signUp(String email, String password, String name) async {
    try {
      // Test MySQL connection first
      final connectionTest = await DatabaseService.testConnection();
      
      if (connectionTest) {
        // MySQL is available - save user to database
        print('✅ Saving user to MySQL database');
        
        final result = await DatabaseService.createUser(
          email: email,
          password: password,
          name: name,
        );
        
        if (result['success']) {
          print('✅ User created in MySQL: $name ($email)');
          return null; // Success
        } else {
          print('❌ Error creating user: ${result['error']}');
          return result['error'] ?? 'Failed to create account';
        }
      } else {
        // Fallback to demo mode
        print('⚠️ MySQL not available, using demo mode');
        await Future.delayed(const Duration(seconds: 1));
        print('✅ Demo: Account created for $name ($email)');
        return null;
      }
    } catch (e) {
      print('❌ Error during signup: $e');
      return 'Failed to create account: $e';
    }
  }

  Future<String?> signIn(String email, String password) async {
    try {
      // Test MySQL connection first
      final connectionTest = await DatabaseService.testConnection();
      
      if (connectionTest) {
        // MySQL is available - authenticate with database
        print('✅ Authenticating with MySQL database');
        
        final result = await DatabaseService.authenticateUser(
          email: email,
          password: password,
        );
        
        if (result['success']) {
          final userData = result['user'];
          
          // Create Flutter User object from database data
          _user = User(
            id: userData['id'],
            appMetadata: {},
            userMetadata: {'email': email, 'name': userData['name']},
            aud: 'authenticated',
            createdAt: userData['created_at'],
          );

          // Get user profile
          final profileResult = await DatabaseService.getUserProfile(userData['id']);
          if (profileResult['success']) {
            _profile = profileResult['profile'];
          } else {
            // Create basic profile if not found
            _profile = Profile(
              id: userData['id'],
              name: userData['name'],
              ecoscore: userData['ecoscore'] ?? 0,
              createdAt: DateTime.parse(userData['created_at']),
              updatedAt: DateTime.parse(userData['updated_at'] ?? userData['created_at']),
            );
          }

          print('✅ User authenticated from MySQL: ${userData['name']}');
          notifyListeners();
          return null;
        } else {
          print('❌ Authentication failed: ${result['error']}');
          return result['error'] ?? 'Invalid credentials';
        }
      } else {
        // Fallback to demo mode
        print('⚠️ MySQL not available, using demo mode');
        await Future.delayed(const Duration(seconds: 1));

        _user = User(
          id: 'demo-user-login',
          appMetadata: {},
          userMetadata: {'email': email},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
        );

        _profile = Profile(
          id: _user!.id,
          name: 'Demo User',
          ecoscore: 85,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        notifyListeners();
        return null;
      }
    } catch (e) {
      print('❌ Error during signin: $e');
      return 'Authentication failed: $e';
    }
  }

  Future<void> signOut() async {
    if (SupabaseConfig.demoMode || SupabaseConfig.client == null) {
      // Demo mode - reset to no user
      _user = null;
      _profile = null;
      notifyListeners();
      return;
    }

    await SupabaseConfig.client!.auth.signOut();
    _profile = null;
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    if (_user != null) {
      await _fetchProfile(_user!.id);
      notifyListeners();
    }
  }
}