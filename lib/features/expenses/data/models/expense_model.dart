import 'package:intl/intl.dart';

import '../../domain/entities/expense.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.date,
    required super.amount,
    required super.category,
    required super.merchant,
    super.notes,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String? ?? '',
      merchant: json['merchant'] as String? ?? '',
      notes: json['notes'] as String?,
    );
  }

  static Map<String, dynamic> createBody({
    required DateTime date,
    required double amount,
    required String category,
    required String merchant,
    String? notes,
  }) {
    return {
      'date': DateFormat('yyyy-MM-dd').format(date),
      'amount': amount,
      'category': category,
      'merchant': merchant,
      'notes': notes?.trim().isEmpty ?? true ? null : notes!.trim(),
    };
  }
}
