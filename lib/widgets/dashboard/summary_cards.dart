import 'package:flutter/material.dart';
import '../../models/dashboard_model.dart';
import '../../utils/formatters.dart';

class SummaryCards extends StatelessWidget {
  final ApiSummary summary;
  const SummaryCards({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildCard(
          context,
          title: 'Total Credit',
          value: summary.credit.totalAmount,
          icon: Icons.arrow_upward,
          color: Colors.green,
        ),
        const SizedBox(height: 16),
        _buildCard(
          context,
          title: 'Total Debit',
          value: summary.debit.totalAmount,
          icon: Icons.arrow_downward,
          color: Colors.red,
        ),
        const SizedBox(height: 16),
        _buildCard(
          context,
          title: 'Current Balance',
          value: summary.balance,
          icon: Icons.account_balance_wallet,
          color: Theme.of(context).colorScheme.primary,
        ),
      ],
    );
  }

  Widget _buildCard(BuildContext context, {required String title, required double value, required IconData icon, required Color color}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(formatCurrency(value), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}