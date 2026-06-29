import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/expense.dart';
import '../../domain/usecases/create_expense.dart';
import '../../domain/usecases/get_expenses.dart';

final selectedMonthProvider = StateProvider<String>((ref) {
  return DateFormat('yyyy-MM').format(DateTime.now());
});

final expenseListProvider = FutureProvider.autoDispose<List<Expense>>((ref) {
  final month = ref.watch(selectedMonthProvider);
  return ref.watch(getExpensesProvider)(month: month);
});

final expenseControllerProvider =
    StateNotifierProvider<ExpenseController, AsyncValue<void>>((ref) {
      return ExpenseController(ref.watch(createExpenseProvider), ref);
    });

class ExpenseController extends StateNotifier<AsyncValue<void>> {
  ExpenseController(this._createExpense, this._ref)
    : super(const AsyncData(null));

  final CreateExpense _createExpense;
  final Ref _ref;

  Future<bool> createExpense({
    required DateTime date,
    required double amount,
    required String category,
    required String merchant,
    String? notes,
  }) async {
    state = const AsyncLoading();
    try {
      await _createExpense(
        date: date,
        amount: amount,
        category: category,
        merchant: merchant,
        notes: notes,
      );
      _ref.invalidate(expenseListProvider);
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
