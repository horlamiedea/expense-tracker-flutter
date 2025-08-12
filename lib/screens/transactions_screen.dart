import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/transaction_model.dart';
import '../widgets/transactions/transaction_list_item.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<Transaction>> _transactionsFuture;

  @override
  void initState() {
    super.initState();
    _transactionsFuture = _fetchTransactions();
  }

  Future<List<Transaction>> _fetchTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? '';
    // getTransactions now returns a dynamic type, which we know is a List
    final dynamic responseData = await _apiService.getTransactions(token);

    // --- CORRECTION IS HERE ---
    // The API returns a List directly. We must cast it as such.
    if (responseData is List) {
      // The response is already the list we need.
      return responseData.map((data) => Transaction.fromJson(data)).toList();
    } else {
      // This will now correctly catch if the API format changes unexpectedly.
      throw Exception('Could not parse transaction list from API response.');
    }
  }

  Future<void> _refreshTransactions() async {
    setState(() {
      _transactionsFuture = _fetchTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Transactions'),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshTransactions,
        child: FutureBuilder<List<Transaction>>(
          future: _transactionsFuture,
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
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No transactions found.'));
            }

            final transactions = snapshot.data!;
            return ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                return TransactionListItem(transaction: transactions[index]);
              },
            );
          },
        ),
      ),
    );
  }
}
