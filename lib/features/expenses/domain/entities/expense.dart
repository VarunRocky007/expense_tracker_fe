class Expense {
  const Expense({
    required this.id,
    required this.date,
    required this.amount,
    required this.category,
    required this.merchant,
    this.notes,
  });

  final String id;
  final DateTime date;
  final double amount;
  final String category;
  final String merchant;
  final String? notes;
}
