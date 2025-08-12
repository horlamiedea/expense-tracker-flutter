class TransactionSummary {
  final double totalAmount;
  TransactionSummary({required this.totalAmount});

  factory TransactionSummary.fromJson(Map<String, dynamic> json) {
    return TransactionSummary(totalAmount: json['total_amount']?.toDouble() ?? 0.0);
  }
}

class ApiSummary {
  final TransactionSummary debit;
  final TransactionSummary credit;
  final double balance;

  ApiSummary({required this.debit, required this.credit, required this.balance});

  factory ApiSummary.fromJson(Map<String, dynamic> json) {
    return ApiSummary(
      debit: TransactionSummary.fromJson(json['debit']),
      credit: TransactionSummary.fromJson(json['credit']),
      balance: json['balance']?.toDouble() ?? 0.0,
    );
  }
}

class SpendingStat {
  final String category;
  final double totalAmount;

  SpendingStat({required this.category, required this.totalAmount});

  factory SpendingStat.fromJson(Map<String, dynamic> json) {
    return SpendingStat(
      category: json['category'] ?? 'Unknown',
      totalAmount: json['total_amount']?.toDouble() ?? 0.0,
    );
  }
}