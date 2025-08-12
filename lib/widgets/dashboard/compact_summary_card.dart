import 'package:flutter/material.dart';
import '../../models/dashboard_model.dart';
import '../../utils/formatters.dart';

class CompactSummaryCard extends StatelessWidget {
  final ApiSummary summary;
  const CompactSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current Balance', style: textTheme.titleMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
            Text(formatCurrency(summary.balance), style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary)),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildFlowItem('Income', summary.credit.totalAmount, Colors.green, Icons.arrow_upward),
                _buildFlowItem('Spent', summary.debit.totalAmount, Colors.red, Icons.arrow_downward),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildFlowItem(String label, double value, Color color, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
            Text(formatCurrency(value), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }
}