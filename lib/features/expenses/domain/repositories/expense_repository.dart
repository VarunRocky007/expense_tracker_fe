import '../entities/expense.dart';

abstract class ExpenseRepository {
  Future<Expense> createExpense({
    required DateTime date,
    required double amount,
    required String category,
    required String merchant,
    String? notes,
  });

  Future<List<Expense>> getExpenses({required String month});
}
