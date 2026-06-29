import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/expense_repository_impl.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

final createExpenseProvider = Provider<CreateExpense>((ref) {
  return CreateExpense(ref.watch(expenseRepositoryProvider));
});

class CreateExpense {
  const CreateExpense(this._repository);

  final ExpenseRepository _repository;

  Future<Expense> call({
    required DateTime date,
    required double amount,
    required String category,
    required String merchant,
    String? notes,
  }) {
    return _repository.createExpense(
      date: date,
      amount: amount,
      category: category,
      merchant: merchant,
      notes: notes,
    );
  }
}
