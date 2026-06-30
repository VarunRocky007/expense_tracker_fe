import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../models/expense_model.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepositoryImpl(ref.watch(apiClientProvider));
});

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Expense> createExpense({
    required DateTime date,
    required double amount,
    required String category,
    required String merchant,
    String? notes,
  }) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      '/expenses',
      data: ExpenseModel.createBody(
        date: date,
        amount: amount,
        category: category,
        merchant: merchant,
        notes: notes,
      ),
    );

    final data = response.data!;
    return ExpenseModel.fromJson(
      data['expense'] as Map<String, dynamic>? ?? data,
    );
  }

  @override
  Future<List<Expense>> getExpenses({required String month}) async {
    final response = await _apiClient.dio.get<List<dynamic>>(
      '/expenses',
      queryParameters: {'month': month},
    );

    return (response.data ?? [])
        .map((json) => ExpenseModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
