import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/expense.dart';
import '../controllers/expense_controller.dart';

class ExpenseListScreen extends ConsumerWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    final expensesState = ref.watch(expenseListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedMonth,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Previous month',
                    onPressed: () => _shiftMonth(ref, selectedMonth, -1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    tooltip: 'Next month',
                    onPressed: () => _shiftMonth(ref, selectedMonth, 1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
            Expanded(
              child: expensesState.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => _ExpenseError(
                  message: error.toString(),
                  onRetry: () => ref.invalidate(expenseListProvider),
                ),
                data: (expenses) => RefreshIndicator(
                  onRefresh: () async =>
                      ref.refresh(expenseListProvider.future),
                  child: expenses.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 180),
                            Center(child: Text('No expenses for this month')),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: expenses.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            return _ExpenseTile(expense: expenses[index]);
                          },
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _shiftMonth(WidgetRef ref, String month, int delta) {
    final date = DateFormat('yyyy-MM').parse(month);
    final shifted = DateTime(date.year, date.month + delta);
    ref.read(selectedMonthProvider.notifier).state = DateFormat(
      'yyyy-MM',
    ).format(shifted);
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final notes = expense.notes?.trim();

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    expense.merchant,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  NumberFormat.currency(
                    symbol: '₹',
                    decimalDigits: 2,
                  ).format(expense.amount),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${DateFormat('yyyy-MM-dd').format(expense.date)} · ${expense.category}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (notes != null && notes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(notes),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExpenseError extends StatelessWidget {
  const _ExpenseError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
