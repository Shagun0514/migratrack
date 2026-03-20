import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_service.dart';

class ApiService {
  final AuthService _authService = AuthService();

  // Get headers with authentication token
  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Log migraine attack
  Future<Map<String, dynamic>> logAttack({
    required DateTime date,
    required Map<String, int> symptoms,
    int? duration,
    int? intensity,
    String? notes,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse(ApiConfig.attacks),
        headers: headers,
        body: jsonEncode({
          'date': date.toIso8601String(),
          'symptoms': symptoms,
          'duration': duration,
          'intensity': (intensity == null || intensity == 0) ? 1 : intensity,
          'notes': notes,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error logging attack: ${e.toString()}',
      };
    }
  }

  // Get all attacks
  Future<Map<String, dynamic>> getAttacks() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(ApiConfig.attacks),
        headers: headers,
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching attacks: ${e.toString()}',
      };
    }
  }

  // Log lifestyle data
  Future<Map<String, dynamic>> logLifestyle({
    required DateTime date,
    double? waterIntake,
    double? sleepHours,
    bool? caffeine,
    bool? alcohol,
    bool? exercise,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse(ApiConfig.lifestyle),
        headers: headers,
        body: jsonEncode({
          'date': date.toIso8601String(),
          'waterIntake': waterIntake,
          'sleepHours': sleepHours,
          'caffeine': caffeine,
          'alcohol': alcohol,
          'exercise': exercise,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error logging lifestyle: ${e.toString()}',
      };
    }
  }

  // Get monthly analytics
  Future<Map<String, dynamic>> getMonthlyAnalytics({
    required int year,
    required int month,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConfig.monthlyAnalytics}?year=$year&month=$month'),
        headers: headers,
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching analytics: ${e.toString()}',
      };
    }
  }

 // Get weather advice
Future<Map<String, dynamic>> getWeatherAdvice() async {
  try {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse(ApiConfig.weatherAdvice),
      headers: headers,
    );

    final data = jsonDecode(response.body);
    return data;
  } catch (e) {
    return {
      'success': false,
      'message': 'Error fetching weather advice: ${e.toString()}',
    };
  }
}


  // Get user profile
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(ApiConfig.profile),
        headers: headers,
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching profile: ${e.toString()}',
      };
    }
  }
  // Update user profile
Future<Map<String, dynamic>> updateProfile({
  required String name,
  String? birthdate,
  bool? periodTracking,
}) async {
  try {
    final headers = await _getHeaders();
    
    Map<String, dynamic> body = {'name': name};
    if (birthdate != null) body['dateOfBirth'] = birthdate;
    if (periodTracking != null) body['periodTracking'] = periodTracking;
    
    final response = await http.put(
      Uri.parse(ApiConfig.profile),
      headers: headers,
      body: jsonEncode(body),
    );

    return jsonDecode(response.body);
  } catch (e) {
    return {
      'success': false,
      'message': 'Error updating profile: ${e.toString()}',
    };
  }
}
}
