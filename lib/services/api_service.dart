import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  final String baseUrl = "https://financetracker.eastus.cloudapp.azure.com/api";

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

  // --- User Authentication ---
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

  // --- THIS METHOD WAS MISSING ---
  Future<Map<String, dynamic>> getUserDetails(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/me/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleObjectResponse(response);
  }

  // --- Transactions ---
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

  Future<Map<String, dynamic>> getTransactionSummary(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/summary/'),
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

  Future<Map<String, dynamic>> authorizeGmail(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/authorize-gmail/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleObjectResponse(response);
  }

  Future<Map<String, dynamic>> syncGmailTransactions(String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/transactions/sync-gmail/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleObjectResponse(response);
  }
}
