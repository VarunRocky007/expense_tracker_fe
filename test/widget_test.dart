import 'package:expense_tracker_fe/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows login screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ExpenseTrackerApp()));

    expect(find.text('AI Expense Tracker'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
  });
}
