import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../widgets/dashboard/balance_card.dart';
import '../widgets/dashboard/quick_access_grid.dart';
import '../widgets/transactions/transaction_list_item.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onViewAll;
  const DashboardScreen({super.key, required this.onViewAll});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();
  Future<Map<String, dynamic>>? _staticDataFuture;

  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _staticDataFuture = _fetchStaticData();
  }

  Future<Map<String, dynamic>> _fetchStaticData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? '';

    try {
      // Future.wait returns a List<Object>, so we need to cast the results.
      final results = await Future.wait([
        _apiService.getUserDetails(token),
        _apiService.getTransactions(token),
      ]);

      // --- CORRECTION IS HERE ---
      // Explicitly cast the results from Object to their expected types.
      final userDetails = results[0] as Map<String, dynamic>;
      final transactionList = results[1] as List<dynamic>;

      final List<Transaction> recentTransactions = transactionList
          .map((data) => Transaction.fromJson(data))
          .take(3)
          .toList();

      return {
        'user': User.fromJson(userDetails),
        'recentTransactions': recentTransactions,
      };
    } catch (e) {
      throw Exception('Failed to load dashboard data: $e');
    }
  }

  Future<void> _refreshDashboard() async {
    setState(() {
      _startDate = DateTime.now().subtract(const Duration(days: 30));
      _endDate = DateTime.now();
      _staticDataFuture = _fetchStaticData();
    });
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null && (picked.start != _startDate || picked.end != _endDate)) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: FutureBuilder<Map<String, dynamic>>(
          future: _staticDataFuture,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              final user = snapshot.data!['user'] as User;
              return Row(
                children: [
                  CircleAvatar(child: Text(user.username.substring(0, 1).toUpperCase())),
                  const SizedBox(width: 12),
                  Text('Hi, ${user.username}'),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshDashboard,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _staticDataFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            if (!snapshot.hasData) {
              return const Center(child: Text('No data available.'));
            }

            final recentTransactions = snapshot.data!['recentTransactions'] as List<Transaction>;

            return ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                BalanceCard(
                  startDate: _startDate,
                  endDate: _endDate,
                  onViewHistory: widget.onViewAll,
                  onSelectDate: () => _selectDateRange(context),
                ),
                const SizedBox(height: 24),
                QuickAccessGrid(onActionCompleted: _refreshDashboard),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recent Transactions', style: Theme.of(context).textTheme.titleLarge),
                    TextButton(
                      onPressed: widget.onViewAll,
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (recentTransactions.isEmpty)
                  const Center(child: Padding(padding: EdgeInsets.all(20.0), child: Text('No recent transactions.')))
                else
                  ...recentTransactions.map((tx) => TransactionListItem(transaction: tx)),
              ],
            );
          },
        ),
      ),
    );
  }
}
