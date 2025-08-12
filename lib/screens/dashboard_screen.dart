import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/dashboard_model.dart';
import '../models/transaction_model.dart';
import '../widgets/dashboard/summary_cards.dart';
import '../widgets/dashboard/quick_actions.dart';
import '../widgets/transactions/transaction_list_item.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();
  Future<Map<String, dynamic>>? _dashboardData;

  @override
  void initState() {
    super.initState();
    _dashboardData = _fetchDashboardData();
  }

  Future<Map<String, dynamic>> _fetchDashboardData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? '';

    try {
      // The results will be a list of dynamic types from Future.wait
      final List<dynamic> results = await Future.wait([
        _apiService.getTransactionSummary(token),       // result[0] is a Map
        _apiService.getSpendingStatistics(token),      // result[1] is a Map
        _apiService.getTransactions(token),            // result[2] is now correctly a List
      ]);

      // --- CORRECTION IS HERE ---
      // Directly access the list from the results of Future.wait
      final List<dynamic> transactionList = results[2];
      final List<Transaction> recentTransactions = transactionList
          .map((data) => Transaction.fromJson(data))
          .take(5)
          .toList();

      return {
        'summary': ApiSummary.fromJson(results[0]),
        'stats': (results[1]['spending_by_category'] as List)
            .map((data) => SpendingStat.fromJson(data))
            .toList(),
        'recentTransactions': recentTransactions,
      };
    } catch (e) {
      throw Exception('Failed to load dashboard: $e');
    }
  }

  void _refreshDashboard() {
    setState(() {
      _dashboardData = _fetchDashboardData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshDashboard,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _dashboardData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Error: ${snapshot.error}'),
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('No data available.'));
          }

          final summary = snapshot.data!['summary'] as ApiSummary;
          final recentTransactions = snapshot.data!['recentTransactions'] as List<Transaction>;

          return RefreshIndicator(
            onRefresh: () async => _refreshDashboard(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  QuickActions(onActionCompleted: _refreshDashboard),
                  const SizedBox(height: 24),
                  SummaryCards(summary: summary),
                  const SizedBox(height: 24),
                  Text('Recent Transactions', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Card(
                    child: recentTransactions.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(20.0),
                            child: Center(child: Text('No recent transactions.')),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: recentTransactions.length,
                            itemBuilder: (context, index) {
                              return TransactionListItem(transaction: recentTransactions[index]);
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
