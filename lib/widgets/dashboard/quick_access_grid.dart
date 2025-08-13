import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';

class QuickAccessGrid extends StatelessWidget {
  final VoidCallback onActionCompleted;
  const QuickAccessGrid({super.key, required this.onActionCompleted});

  // Handles API calls for Sync and Categorize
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

  // --- NEW METHOD: Shows the date picker modal for the report ---
  void _showReportModal(BuildContext context) {
    DateTimeRange? selectedDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 30)),
      end: DateTime.now(),
    );

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        bool isLoading = false;
        // Use StatefulBuilder to manage the state within the dialog
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Generate PDF Report'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select a date range for the report. The PDF will be sent to your email.'),
                  const SizedBox(height: 20),
                  Center(
                    child: TextButton.icon(
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        '${DateFormat.yMMMd().format(selectedDateRange!.start)} - ${DateFormat.yMMMd().format(selectedDateRange!.end)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () async {
                        final picked = await showDateRangePicker(
                          context: context,
                          initialDateRange: selectedDateRange,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setDialogState(() {
                            selectedDateRange = picked;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('Cancel'),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          setDialogState(() => isLoading = true);
                          final scaffoldMessenger = ScaffoldMessenger.of(context);
                          final apiService = ApiService();
                          final prefs = await SharedPreferences.getInstance();
                          final token = prefs.getString('accessToken') ?? '';

                          try {
                            final response = await apiService.emailPdfReport(
                              token,
                              startDate: selectedDateRange!.start,
                              endDate: selectedDateRange!.end,
                            );
                            scaffoldMessenger.showSnackBar(SnackBar(
                              content: Text(response['message'] ?? 'Report generation started!'),
                              backgroundColor: Colors.green,
                            ));
                          } catch (e) {
                            scaffoldMessenger.showSnackBar(SnackBar(
                              content: Text('Error: $e'),
                              backgroundColor: Colors.red,
                            ));
                          } finally {
                             if(context.mounted) Navigator.of(dialogContext).pop();
                          }
                        },
                  child: isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Generate'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Actions', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        // --- MODIFIED: Added the new Report button ---
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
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
            _QuickAccessButton(
              icon: Icons.picture_as_pdf_outlined,
              label: 'Report',
              onTap: () => _showReportModal(context),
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
