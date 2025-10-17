import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../config/mysql_config.dart';
import '../models/challenge.dart';
import '../models/profile.dart';

class DatabaseService {
  // User operations
  static Future<Map<String, dynamic>> createUser({
    required String email,
    required String password,
    required String name,
  }) async {
    // Hash password
    final passwordHash = _hashPassword(password);
    
    final result = await MySQLConfig.createUser(
      email: email,
      passwordHash: passwordHash,
      name: name,
    );
    
    if (result['success']) {
      return {
        'success': true,
        'user': result['data'],
      };
    } else {
      return {
        'success': false,
        'error': result['error'],
      };
    }
  }

  static Future<Map<String, dynamic>> authenticateUser({
    required String email,
    required String password,
  }) async {
    final result = await MySQLConfig.getUserByEmail(email);
    
    if (result['success'] && result['data'] != null) {
      final user = result['data'];
      final storedHash = user['password_hash'];
      final inputHash = _hashPassword(password);
      
      if (storedHash == inputHash) {
        return {
          'success': true,
          'user': user,
        };
      } else {
        return {
          'success': false,
          'error': 'Invalid password',
        };
      }
    } else {
      return {
        'success': false,
        'error': 'User not found',
      };
    }
  }

  static Future<Map<String, dynamic>> getUserProfile(String userId) async {
    final result = await MySQLConfig.getUserById(userId);
    
    if (result['success'] && result['data'] != null) {
      final userData = result['data'];
      final profile = Profile(
        id: userData['id'],
        name: userData['name'],
        ecoscore: userData['ecoscore'] ?? 0,
        createdAt: DateTime.parse(userData['created_at']),
        updatedAt: DateTime.parse(userData['updated_at']),
      );
      
      return {
        'success': true,
        'profile': profile,
      };
    } else {
      return {
        'success': false,
        'error': result['error'] ?? 'Profile not found',
      };
    }
  }

  static Future<Map<String, dynamic>> updateUserEcoScore(String userId, int ecoscore) async {
    return await MySQLConfig.updateUserEcoScore(userId, ecoscore);
  }

  // Challenge operations
  static Future<List<Challenge>> getAllChallenges() async {
    final result = await MySQLConfig.getAllChallenges();
    
    if (result['success'] && result['data'] != null) {
      final List<dynamic> challengesData = result['data'];
      return challengesData.map((data) => Challenge.fromJson(data)).toList();
    }
    
    return [];
  }

  static Future<Challenge?> getChallengeById(String id) async {
    final result = await MySQLConfig.getChallengeById(id);
    
    if (result['success'] && result['data'] != null) {
      return Challenge.fromJson(result['data']);
    }
    
    return null;
  }

  static Future<List<Challenge>> getChallengesByCategory(String categoryName) async {
    final result = await MySQLConfig.getChallengesByCategory(categoryName);
    
    if (result['success'] && result['data'] != null) {
      final List<dynamic> challengesData = result['data'];
      return challengesData.map((data) => Challenge.fromJson(data)).toList();
    }
    
    return [];
  }

  // User Challenge operations
  static Future<List<UserChallenge>> getUserChallenges(String userId) async {
    final result = await MySQLConfig.getUserChallenges(userId);
    
    if (result['success'] && result['data'] != null) {
      final List<dynamic> userChallengesData = result['data'];
      return userChallengesData.map((data) => UserChallenge.fromJson(data)).toList();
    }
    
    return [];
  }

  static Future<Map<String, dynamic>> startChallenge({
    required String userId,
    required String challengeId,
    required int target,
  }) async {
    return await MySQLConfig.startChallenge(
      userId: userId,
      challengeId: challengeId,
      target: target,
    );
  }

  static Future<Map<String, dynamic>> updateChallengeProgress({
    required String userChallengeId,
    required int newProgress,
  }) async {
    return await MySQLConfig.updateChallengeProgress(
      userChallengeId: userChallengeId,
      newProgress: newProgress,
    );
  }

  static Future<Map<String, dynamic>> completeChallenge(String userChallengeId) async {
    return await MySQLConfig.completeChallenge(userChallengeId);
  }

  // Category operations
  static Future<List<Map<String, dynamic>>> getAllCategories() async {
    final result = await MySQLConfig.getAllCategories();
    
    if (result['success'] && result['data'] != null) {
      return List<Map<String, dynamic>>.from(result['data']);
    }
    
    return [];
  }

  // Transaction operations (for future use)
  static Future<Map<String, dynamic>> createTransaction({
    required String userId,
    required double amount,
    required String type,
    required String category,
    required String description,
    required DateTime date,
    required double ecoImpact,
  }) async {
    return await MySQLConfig.createTransaction(
      userId: userId,
      amount: amount,
      type: type,
      category: category,
      description: description,
      date: date,
      ecoImpact: ecoImpact,
    );
  }

  static Future<List<Map<String, dynamic>>> getUserTransactions(String userId) async {
    final result = await MySQLConfig.getUserTransactions(userId);
    
    if (result['success'] && result['data'] != null) {
      return List<Map<String, dynamic>>.from(result['data']);
    }
    
    return [];
  }

  // Utility functions
  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  static Future<bool> testConnection() async {
    return await MySQLConfig.testConnection();
  }

  // Demo mode fallback
  static bool get isDemoMode {
    return MySQLConfig.isDemoMode;
  }
}
