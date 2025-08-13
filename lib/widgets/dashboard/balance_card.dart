import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../models/dashboard_model.dart';
import '../../services/api_service.dart';
import '../../utils/formatters.dart';

class BalanceCard extends StatefulWidget {
  final DateTime startDate;
  final DateTime endDate;
  final VoidCallback onViewHistory;
  final VoidCallback onSelectDate;

  const BalanceCard({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.onViewHistory,
    required this.onSelectDate,
  });

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  final ApiService _apiService = ApiService();
  Future<ApiSummary>? _summaryFuture;

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  // This is key: when the dates from the parent DashboardScreen change, this method is called.
  @override
  void didUpdateWidget(BalanceCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startDate != oldWidget.startDate || widget.endDate != oldWidget.endDate) {
      _fetchSummary();
    }
  }

  // Helper to format dates for the API call.
  String _formatDateForApi(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  // Fetches the summary data and updates the state.
  void _fetchSummary() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? '';
    setState(() {
      _summaryFuture = _apiService.getTransactionSummary(
        token,
        startDate: _formatDateForApi(widget.startDate),
        endDate: _formatDateForApi(widget.endDate),
      ).then((data) => ApiSummary.fromJson(data));
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: colorScheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: FutureBuilder<ApiSummary>(
          future: _summaryFuture,
          builder: (context, snapshot) {
            // This is the scoped loading indicator.
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 100, // Give it a fixed height while loading
                child: Center(child: CircularProgressIndicator(color: Colors.black54)),
              );
            }
            if (snapshot.hasError) {
              return SizedBox(
                height: 100,
                child: Center(child: Text('Error loading summary', style: TextStyle(color: Colors.black87))),
              );
            }
            if (snapshot.hasData) {
              final summary = snapshot.data!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: widget.onSelectDate,
                    child: Row(
                      children: [
                        Text(
                          'Available Balance',
                          style: textTheme.titleMedium?.copyWith(color: Colors.black54),
                        ),
                        const Icon(Icons.edit, size: 16, color: Colors.black54),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        formatCurrency(summary.balance),
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onViewHistory,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.black87,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        child: const Row(
                          children: [
                            Text('History'),
                            Icon(Icons.chevron_right, size: 18),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }
            return const SizedBox(height: 100); // Fallback empty box
          },
        ),
      ),
    );
  }
}