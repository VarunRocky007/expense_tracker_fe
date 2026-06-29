import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/expense_repository_impl.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

final getExpensesProvider = Provider<GetExpenses>((ref) {
  return GetExpenses(ref.watch(expenseRepositoryProvider));
});

class GetExpenses {
  const GetExpenses(this._repository);

  final ExpenseRepository _repository;

  Future<List<Expense>> call({required String month}) {
    return _repository.getExpenses(month: month);
  }
}
