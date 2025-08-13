import 'package:flutter/material.dart';
import '../../models/transaction_model.dart';
import '../../utils/formatters.dart';

class TransactionListItem extends StatelessWidget {
  final Transaction transaction;
  const TransactionListItem({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final Color color = transaction.isDebit ? Colors.red.shade400 : Colors.green.shade400;
    // --- UPDATED: Using new icons as requested ---
    final IconData icon = transaction.isDebit ? Icons.arrow_outward : Icons.arrow_downward;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isDarkMode ? color.withOpacity(0.2) : color.withOpacity(0.1),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        transaction.narration,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${formatDate(transaction.date)} • ${transaction.category?.name ?? 'Uncategorized'}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: Text(
        '${transaction.isDebit ? '-' : '+'}${formatCurrency(transaction.amount)}',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: color,
          fontSize: 16,
        ),
      ),
    );
  }
}
