import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Note: You will need image_picker package for upload functionality

class QuickActions extends StatelessWidget {
  final VoidCallback onActionCompleted;
  const QuickActions({super.key, required this.onActionCompleted});

  Future<void> _handleAction(BuildContext context, String action) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final apiService = ApiService();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? '';

    try {
      String message = '';
      if (action == 'sync') {
        final response = await apiService.syncGmailTransactions(token);
        message = response['message'] ?? 'Sync started!';
      } else if (action == 'categorize') {
        final response = await apiService.categorizeTransactions(token);
        message = response['message'] ?? 'Categorization started!';
      }
      scaffoldMessenger.showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.green));
      onActionCompleted(); // Refresh dashboard
    } catch (e) {
      scaffoldMessenger.showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12.0,
      runSpacing: 12.0,
      children: [
        ElevatedButton.icon(
          onPressed: () { /* TODO: Implement upload receipt */ },
          icon: const Icon(Icons.cloud_upload),
          label: const Text('Upload Receipt'),
        ),
        ElevatedButton.icon(
          onPressed: () => _handleAction(context, 'sync'),
          icon: const Icon(Icons.sync),
          label: const Text('Sync Gmail'),
        ),
        ElevatedButton.icon(
          onPressed: () => _handleAction(context, 'categorize'),
          icon: const Icon(Icons.category),
          label: const Text('Categorize'),
        ),
      ],
    );
  }
}