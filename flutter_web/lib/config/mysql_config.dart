import 'dart:convert';
import 'package:http/http.dart' as http;

class MySQLConfig {
  // MySQL Database Configuration
  static const String baseUrl = 'http://localhost:3000/api'; // Node.js backend URL
  
  // For demo purposes, you can also use a direct MySQL connection
  // In production, use environment variables
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Database connection helper methods
  static Future<Map<String, dynamic>> _makeRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      
      http.Response response;
      
      switch (method.toUpperCase()) {
        case 'GET':
          response = await http.get(uri, headers: headers);
          break;
        case 'POST':
          response = await http.post(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          );
          break;
        case 'PUT':
          response = await http.put(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          );
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers);
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data,
        };
      } else {
        return {
          'success': false,
          'error': 'HTTP ${response.statusCode}: ${response.body}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Connection error: $e',
      };
    }
  }

  // User operations
  static Future<Map<String, dynamic>> createUser({
    required String email,
    required String passwordHash,
    required String name,
  }) async {
    return await _makeRequest('POST', '/users', body: {
      'email': email,
      'password_hash': passwordHash,
      'name': name,
    });
  }

  static Future<Map<String, dynamic>> getUserByEmail(String email) async {
    return await _makeRequest('GET', '/users/email/$email');
  }

  static Future<Map<String, dynamic>> getUserById(String id) async {
    return await _makeRequest('GET', '/users/$id');
  }

  static Future<Map<String, dynamic>> updateUserEcoScore(String userId, int ecoscore) async {
    return await _makeRequest('PUT', '/users/$userId/ecoscore', body: {
      'ecoscore': ecoscore,
    });
  }

  // Challenge operations
  static Future<Map<String, dynamic>> getAllChallenges() async {
    return await _makeRequest('GET', '/challenges');
  }

  static Future<Map<String, dynamic>> getChallengeById(String id) async {
    return await _makeRequest('GET', '/challenges/$id');
  }

  static Future<Map<String, dynamic>> getChallengesByCategory(String categoryName) async {
    return await _makeRequest('GET', '/challenges/category/$categoryName');
  }

  // User Challenge operations
  static Future<Map<String, dynamic>> getUserChallenges(String userId) async {
    return await _makeRequest('GET', '/user-challenges/user/$userId');
  }

  static Future<Map<String, dynamic>> startChallenge({
    required String userId,
    required String challengeId,
    required int target,
  }) async {
    return await _makeRequest('POST', '/user-challenges', body: {
      'user_id': userId,
      'challenge_id': challengeId,
      'target': target,
    });
  }

  static Future<Map<String, dynamic>> updateChallengeProgress({
    required String userChallengeId,
    required int newProgress,
  }) async {
    return await _makeRequest('PUT', '/user-challenges/$userChallengeId/progress', body: {
      'progress': newProgress,
    });
  }

  static Future<Map<String, dynamic>> completeChallenge(String userChallengeId) async {
    return await _makeRequest('PUT', '/user-challenges/$userChallengeId/complete');
  }

  // Category operations
  static Future<Map<String, dynamic>> getAllCategories() async {
    return await _makeRequest('GET', '/categories');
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
    return await _makeRequest('POST', '/transactions', body: {
      'user_id': userId,
      'amount': amount,
      'type': type,
      'category': category,
      'description': description,
      'date': date.toIso8601String(),
      'eco_impact': ecoImpact,
    });
  }

  static Future<Map<String, dynamic>> getUserTransactions(String userId) async {
    return await _makeRequest('GET', '/transactions/user/$userId');
  }

  // Demo mode check
  static bool get isDemoMode {
    return baseUrl.contains('localhost') && baseUrl.contains('3000');
  }

  // Test connection
  static Future<bool> testConnection() async {
    try {
      final result = await _makeRequest('GET', '/health');
      return result['success'] == true;
    } catch (e) {
      print('❌ MySQL connection test failed: $e');
      return false;
    }
  }
}
