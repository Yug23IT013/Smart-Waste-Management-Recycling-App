import 'package:logger/logger.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

/// Service to handle API communication for waste log sync
class ApiService {
  final String baseUrl;
  final Logger logger = Logger();

  ApiService({this.baseUrl = 'http://localhost:3000/api'});

  /// Upload waste logs to server
  Future<Map<String, dynamic>> uploadWasteLogs(
    List<Map<String, dynamic>> logs,
    String? token,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/waste-logs/sync'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'logs': logs}),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        logger.i('Waste logs synced successfully');
        return {'success': true, 'data': data};
      } else {
        final error = jsonDecode(response.body) as Map<String, dynamic>;
        logger.e('Error syncing waste logs: ${response.statusCode}');
        return {
          'success': false,
          'error': error['message'] ?? 'Unknown error',
        };
      }    } catch (e) {
      // Server is offline - logs stay queued locally for later sync
      logger.w('Server unavailable. Logs queued for sync when connection restored.');
      return {
        'success': false,
        'error': 'Server offline',
      };
    }
  }

  /// Fetch waste guidance/tips
  Future<Map<String, dynamic>> getWasteGuidance(String category) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/guidance?category=$category'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        logger.i('Waste guidance fetched for category: $category');
        return {'success': true, 'data': data};
      } else {
        logger.e('Error fetching waste guidance: ${response.statusCode}');
        return {
          'success': false,
          'error': 'Failed to fetch guidance',
        };
      }    } catch (e) {
      logger.w('Failed to fetch waste guidance (server offline)');
      return {
        'success': false,
        'error': 'Server offline',
      };
    }
  }

  /// Get reward points for user
  Future<Map<String, dynamic>> getRewardPoints(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/$userId/rewards'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        logger.i('Reward points fetched for user: $userId');
        return {'success': true, 'data': data};
      } else {
        logger.e('Error fetching reward points: ${response.statusCode}');
        return {
          'success': false,
          'error': 'Failed to fetch rewards',
        };
      }    } catch (e) {
      logger.w('Failed to fetch reward points (server offline)');
      return {
        'success': false,
        'error': 'Server offline',
      };
    }
  }
}
