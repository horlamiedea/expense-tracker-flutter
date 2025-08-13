import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';

class QuickAccessGrid extends StatelessWidget {
  final VoidCallback onActionCompleted;
  const QuickAccessGrid({super.key, required this.onActionCompleted});

  Future<void> _handleAction(BuildContext context, String action) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final apiService = ApiService();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? '';

    scaffoldMessenger.showSnackBar(SnackBar(content: Text('Processing $action...')));

    try {
      String message = '';
      if (action == 'sync') {
        final response = await apiService.syncGmailTransactions(token);
        message = response['message'] ?? 'Sync started!';
      } else if (action == 'categorize') {
        final response = await apiService.categorizeTransactions(token);
        message = response['message'] ?? 'Categorization started!';
      }
      scaffoldMessenger.removeCurrentSnackBar();
      scaffoldMessenger.showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.green));
      onActionCompleted();
    } catch (e) {
      scaffoldMessenger.removeCurrentSnackBar();
      scaffoldMessenger.showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Actions', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _QuickAccessButton(
              icon: Icons.cloud_upload_outlined,
              label: 'Upload',
              onTap: () { /* TODO: Implement upload receipt */ },
            ),
            _QuickAccessButton(
              icon: Icons.sync,
              label: 'Sync',
              onTap: () => _handleAction(context, 'sync'),
            ),
            _QuickAccessButton(
              icon: Icons.category_outlined,
              label: 'Categorize',
              onTap: () => _handleAction(context, 'categorize'),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickAccessButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAccessButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: colorScheme.primary),
          ),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
