import 'package:flutter/material.dart';
import '../config/supabase_config.dart';
import '../config/mysql_config.dart';
import '../services/database_service.dart';
import '../models/challenge.dart';
import '../utils/demo_data.dart';

class ChallengesProvider extends ChangeNotifier {
  List<Challenge> _challenges = [];
  List<UserChallenge> _userChallenges = [];
  bool _loading = false;

  List<Challenge> get challenges => _challenges;
  List<UserChallenge> get userChallenges => _userChallenges;
  bool get loading => _loading;

  // Get available challenges (not started by user)
  List<Challenge> get availableChallenges {
    return _challenges.where((challenge) {
      return !_userChallenges.any((uc) => 
        uc.challengeId == challenge.id && uc.status == 'active');
    }).toList();
  }

  // Get active challenges
  List<UserChallenge> get activeChallenges {
    return _userChallenges.where((uc) => uc.status == 'active').toList();
  }

  // Get completed challenges
  List<UserChallenge> get completedChallenges {
    return _userChallenges.where((uc) => uc.status == 'completed').toList();
  }

  // Get total points earned
  int get totalPointsEarned {
    return completedChallenges.fold(0, (sum, uc) {
      final challenge = _challenges.firstWhere((c) => c.id == uc.challengeId);
      return sum + challenge.points;
    });
  }

  Future<void> initialize({String? userId}) async {
    _loading = true;
    notifyListeners();

    try {
      // Test MySQL connection first
      final connectionTest = await DatabaseService.testConnection();
      
      if (connectionTest) {
        // MySQL is available - load from database
        print('✅ Loading challenges from MySQL database');
        
        final challenges = await DatabaseService.getAllChallenges();
        _challenges = challenges;
        
        // Load user challenges if userId is provided
        if (userId != null) {
          print('✅ Loading user challenges for user: $userId');
          await _loadUserChallenges(userId);
        } else {
          _userChallenges = [];
        }
        
        print('✅ Loaded ${_challenges.length} challenges from MySQL');
      } else {
        // Fallback to demo data
        print('⚠️ MySQL not available, using demo data');
        DemoData.ensureInitialized();
        _challenges = DemoData.challenges;
        _userChallenges = DemoData.userChallenges;
      }
    } catch (e) {
      print('❌ Error loading challenges: $e');
      print('🎭 Falling back to demo data');
      
      // Fallback to demo data on any error
      DemoData.ensureInitialized();
      _challenges = DemoData.challenges;
      _userChallenges = DemoData.userChallenges;
    }

    _loading = false;
    notifyListeners();
  }

  Future<String?> startChallenge(Challenge challenge, {String? userId}) async {
    try {
      // Test MySQL connection first
      final connectionTest = await DatabaseService.testConnection();
      
      if (connectionTest) {
        // MySQL is available - save to database
        final result = await DatabaseService.startChallenge(
          userId: userId ?? 'demo-user-login',
          challengeId: challenge.id,
          target: _getTargetForChallenge(challenge),
        );
        
        if (result['success']) {
          // Refresh user challenges from database
          await _loadUserChallenges(userId ?? 'demo-user-login');
          return null;
        } else {
          return result['error'] ?? 'Failed to start challenge';
        }
      } else {
        // Fallback to demo data
        await Future.delayed(const Duration(milliseconds: 300));
        
        // Check if already active
        final existing = _userChallenges.any((uc) => 
          uc.challengeId == challenge.id && uc.status == 'active');
        
        if (existing) {
          return 'You have already started this challenge!';
        }

        final userChallenge = UserChallenge(
          id: 'demo-uc-${DateTime.now().millisecondsSinceEpoch}',
          userId: 'demo-user-login',
          challengeId: challenge.id,
          status: 'active',
          progress: 0,
          target: _getTargetForChallenge(challenge),
          startedAt: DateTime.now(),
          completedAt: null,
        );

        DemoData.addUserChallenge(userChallenge);
        _userChallenges = DemoData.userChallenges;
        notifyListeners();
        return null;
      }
    } catch (e) {
      print('❌ Error starting challenge: $e');
      return 'Failed to start challenge: $e';
    }
  }

  Future<String?> completeChallenge(UserChallenge userChallenge) async {
    try {
      // Test MySQL connection first
      final connectionTest = await DatabaseService.testConnection();
      
      if (connectionTest) {
        // MySQL is available - complete in database
        final result = await DatabaseService.completeChallenge(userChallenge.id);
        
        if (result['success']) {
          // Refresh user challenges from database
          await _loadUserChallenges(userChallenge.userId);
          notifyListeners(); // Ensure UI updates
          print('✅ Challenge completed successfully, refreshed user challenges');
          return null;
        } else {
          return result['error'] ?? 'Failed to complete challenge';
        }
      } else {
        // Fallback to demo data
        await Future.delayed(const Duration(milliseconds: 300));
        
        DemoData.completeUserChallenge(userChallenge.id);
        _userChallenges = DemoData.userChallenges;
        notifyListeners();
        return null;
      }
    } catch (e) {
      print('❌ Error completing challenge: $e');
      return 'Failed to complete challenge: $e';
    }
  }

  Future<String?> updateProgress(UserChallenge userChallenge, int newProgress) async {
    try {
      // Test MySQL connection first
      final connectionTest = await DatabaseService.testConnection();
      
      if (connectionTest) {
        // MySQL is available - update in database
        final result = await DatabaseService.updateChallengeProgress(
          userChallengeId: userChallenge.id,
          newProgress: newProgress,
        );
        
        if (result['success']) {
          // Refresh user challenges from database
          await _loadUserChallenges(userChallenge.userId);
          return null;
        } else {
          return result['error'] ?? 'Failed to update progress';
        }
      } else {
        // Fallback to demo data
        await Future.delayed(const Duration(milliseconds: 200));
        
        DemoData.updateUserChallengeProgress(userChallenge.id, newProgress);
        _userChallenges = DemoData.userChallenges;
        notifyListeners();
        return null;
      }
    } catch (e) {
      print('❌ Error updating progress: $e');
      return 'Failed to update progress: $e';
    }
  }

  int _getTargetForChallenge(Challenge challenge) {
    if (challenge.title.contains('5 times')) return 5;
    if (challenge.title.contains('3 purchases')) return 3;
    if (challenge.title.contains('7 days')) return 7;
    if (challenge.title.contains('10 days')) return 10;
    return 1;
  }

  String getCategoryIcon(String category) {
    switch (category) {
      case 'daily':
        return '📅';
      case 'weekly':
        return '🌿';
      case 'monthly':
        return '🌍';
      case 'milestone':
        return '🎖️';
      case 'transport':
        return '🚲';
      case 'shopping':
        return '🛍️';
      case 'lifestyle':
        return '🌱';
      case 'energy':
        return '⚡';
      default:
        return '✨';
    }
  }

  String getCategoryName(String category) {
    switch (category) {
      case 'daily':
        return 'Daily';
      case 'weekly':
        return 'Weekly';
      case 'monthly':
        return 'Monthly';
      case 'milestone':
        return 'Milestone';
      default:
        return category;
    }
  }

  Color getCategoryColor(String category) {
    switch (category) {
      case 'daily':
        return const Color(0xFF3B82F6); // Blue
      case 'weekly':
        return const Color(0xFF10B981); // Green
      case 'monthly':
        return const Color(0xFF8B5CF6); // Purple
      case 'milestone':
        return const Color(0xFFF59E0B); // Gold
      default:
        return const Color(0xFF6B7280); // Gray
    }
  }

  Challenge? getChallengeById(String id) {
    try {
      return _challenges.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  // Load user challenges from database
  Future<void> _loadUserChallenges(String userId) async {
    try {
      final connectionTest = await DatabaseService.testConnection();
      
      if (connectionTest) {
        final userChallenges = await DatabaseService.getUserChallenges(userId);
        _userChallenges = userChallenges;
        notifyListeners();
      }
    } catch (e) {
      print('❌ Error loading user challenges: $e');
    }
  }

  // Load user challenges (public method)
  Future<void> loadUserChallenges(String userId) async {
    await _loadUserChallenges(userId);
  }
}
