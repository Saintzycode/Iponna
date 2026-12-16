class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.accountId,
  });

  final String id;
  final String title;

  /// Id of the [LedgerCategory] this belongs to.
  final String category;

  /// Negative for expenses, positive for income, in pesos.
  final double amount;
  final DateTime date;

  /// Wallet the money moved through. Older entries may not have one.
  final String? accountId;

  bool get isExpense => amount < 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'date': date.toIso8601String(),
        if (accountId != null) 'accountId': accountId,
      };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        amount: (json['amount'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
        accountId: json['accountId'] as String?,
      );
}
