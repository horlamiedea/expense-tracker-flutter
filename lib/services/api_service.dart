import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:http/io_client.dart';
import 'package:intl/intl.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  final String baseUrl = "https://financetracker.eastus.cloudapp.azure.com/api";

  // --- CACHING LOGIC ---
  // A private variable to hold the cached user details.
  Map<String, dynamic>? _cachedUserDetails;

  // A public method to clear the cache, e.g., on logout or refresh.
  void clearUserCache() {
    _cachedUserDetails = null;
  }

  Map<String, dynamic> _handleObjectResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      return jsonDecode(response.body);
    } else {
      String errorMessage = 'An unknown error occurred.';
      try {
        final errorData = jsonDecode(response.body);
        errorMessage = errorData['detail'] ?? errorData['message'] ?? 'Request failed with status: ${response.statusCode}';
      } catch (e) {
        errorMessage = 'Request failed with status: ${response.statusCode}';
      }
      throw ApiException(errorMessage);
    }
  }

  Future<Map<String, dynamic>> emailPdfReport(String token, {DateTime? startDate, DateTime? endDate}) async {
    final body = <String, String>{};
    final DateFormat formatter = DateFormat('yyyy-MM-dd');

    if (startDate != null) {
      body['start_date'] = formatter.format(startDate);
    }
    if (endDate != null) {
      body['end_date'] = formatter.format(endDate);
    }

    final response = await http.post(
      Uri.parse('$baseUrl/transactions/report/email/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return _handleObjectResponse(response);
  }

  Future<Map<String, dynamic>> register(String username, String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/register/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'email': email, 'password': password}),
    );
    return _handleObjectResponse(response);
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/token/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    return _handleObjectResponse(response);
  }

  // --- MODIFIED: This method now uses the cache ---
  Future<Map<String, dynamic>> getUserDetails(String token) async {
    if (_cachedUserDetails != null) {
      return _cachedUserDetails!;
    }
    final response = await http.get(
      Uri.parse('$baseUrl/users/me/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    _cachedUserDetails = _handleObjectResponse(response);
    return _cachedUserDetails!;
  }

  Future<List<dynamic>> getTransactions(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/get/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return [];
      return jsonDecode(response.body);
    } else {
      String errorMessage = 'An unknown error occurred.';
      try {
        final errorData = jsonDecode(response.body);
        errorMessage = errorData['detail'] ?? errorData['message'] ?? 'Request failed with status: ${response.statusCode}';
      } catch (e) {
        errorMessage = 'Request failed with status: ${response.statusCode}';
      }
      throw ApiException(errorMessage);
    }
  }

  Future<Map<String, dynamic>> getTransactionSummary(String token, {String? startDate, String? endDate}) async {
    var uri = Uri.parse('$baseUrl/transactions/summary/');
    if (startDate != null && endDate != null) {
      uri = uri.replace(queryParameters: {
        'startdate': startDate,
        'enddate': endDate,
      });
    }
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleObjectResponse(response);
  }

  Future<Map<String, dynamic>> getSpendingStatistics(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/spending-statistics/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleObjectResponse(response);
  }

  Future<Map<String, dynamic>> categorizeTransactions(String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/transactions/categorize/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleObjectResponse(response);
  }

  Future<String> authorizeGmail(String token) async {
    final baseClient = HttpClient();
    baseClient.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
    final client = IOClient(baseClient);

    final request = http.Request('GET', Uri.parse('$baseUrl/transactions/authorize-gmail/'))
      ..headers['Authorization'] = 'Bearer $token'
      ..followRedirects = false;

    final streamedResponse = await client.send(request);

    if (streamedResponse.statusCode == 302) {
      final location = streamedResponse.headers['location'];
      if (location != null) {
        return location;
      } else {
        throw ApiException('Redirect location not found in response.');
      }
    } else {
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);
      throw ApiException(data['detail'] ?? 'Failed to start authorization.');
    }
  }

  Future<Map<String, dynamic>> syncGmailTransactions(String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/transactions/sync-gmail/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleObjectResponse(response);
  }
}
