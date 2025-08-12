import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  final String baseUrl = "https://financetracker.eastus.cloudapp.azure.com/api"; // Replace with your Django backend URL

  Future<Map<String, dynamic>> register(String username, String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/register/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'email': email, 'password': password}),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/token/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getUserDetails(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/me/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getTransactions(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/get/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> uploadReceipt(String token, String filePath) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/receipts/upload/'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(await http.MultipartFile.fromPath('image', filePath));

    var response = await request.send();
    return _handleResponse(await http.Response.fromStream(response));
  }

  Future<Map<String, dynamic>> authorizeGmail(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/authorize-gmail/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> gmailOAuth2Callback(String code, String state) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/oauth2callback/?code=$code&state=$state'),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> syncGmailTransactions(String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/transactions/sync-gmail/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateTransaction(String token, int pk, Map<String, dynamic> data) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/transactions/$pk/'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getBudgetSuggestion(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/budget-suggestion/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> categorizeTransactions(String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/transactions/categorize/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getTransactionSummary(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/summary/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getSpendingStatistics(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/spending-statistics/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> downloadPdfReport(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/report/download/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> reprocessFailedEmails(String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/transactions/reprocess-failed/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getBudgets(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/budget/budgets/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> createBudget(String token, Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/transactions/budget/budgets/'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateBudget(String token, int pk, Map<String, dynamic> data) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/transactions/budget/budgets/$pk/'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> deleteBudget(String token, int pk) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/transactions/budget/budgets/$pk/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return _handleResponse(response);
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load data: ${response.statusCode}');
    }
  }
}
