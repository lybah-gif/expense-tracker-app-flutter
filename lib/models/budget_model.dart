class Budget {
  final String id;
  final String category;
  final double amountLimit;
  final String period; // 'Weekly' or 'Monthly'

  Budget({
    required this.id,
    required this.category,
    required this.amountLimit,
    required this.period,
  });

  Map<String, dynamic> toMap() => {
    'category': category,
    'amountLimit': amountLimit,
    'period': period,
  };

  factory Budget.fromMap(String id, Map<String, dynamic> map) {
    return Budget(
      id: id,
      category: map['category'] ?? '',
      amountLimit: (map['amountLimit'] ?? 0.0).toDouble(),
      period: map['period'] ?? 'Monthly',
    );
  }
}
