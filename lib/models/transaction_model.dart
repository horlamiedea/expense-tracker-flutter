class Category {
  final String name;
  Category({required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(name: json['name'] ?? 'Uncategorized');
  }
}

class Transaction {
  final int id;
  final String narration;
  final double amount;
  final String transactionType;
  final DateTime date;
  final Category? category;

  Transaction({
    required this.id,
    required this.narration,
    required this.amount,
    required this.transactionType,
    required this.date,
    this.category,
  });

  bool get isDebit => transactionType == 'debit';

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      narration: json['narration'] ?? 'No description',
      amount: double.parse(json['amount'].toString()),
      transactionType: json['transaction_type'],
      date: DateTime.parse(json['date']),
      category: json['category'] != null ? Category.fromJson(json['category']) : null,
    );
  }
}