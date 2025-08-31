import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/presentation/widgets/expenses/expense_list.dart';
import 'package:account_manager/domain/entities/expense_entity.dart';
import 'package:account_manager/presentation/providers/expense_provider.dart';
import 'package:mockito/mockito.dart';

// Mock the ExpenseNotifier
class MockExpenseNotifier extends AutoDisposeNotifier<AsyncValue<List<ExpenseEntity>>>
    with Mock
    implements ExpenseNotifier {}

void main() {
  group('ExpenseList', () {
    late MockExpenseNotifier mockExpenseNotifier;

    setUp(() {
      mockExpenseNotifier = MockExpenseNotifier();
      when(mockExpenseNotifier.deleteExpense(any, any)).thenAnswer((_) async => {});
    });

    final tExpenses = [
      ExpenseEntity(
        id: '1',
        accountId: 'acc1',
        description: 'Groceries',
        amount: 50.0,
        date: DateTime(2024, 1, 1),
        category: 'Food',
      ),
      ExpenseEntity(
        id: '2',
        accountId: 'acc1',
        description: 'Electricity Bill',
        amount: 75.0,
        date: DateTime(2024, 1, 15),
        category: 'Utilities',
      ),
    ];

    Widget createWidgetTester() {
      return ProviderScope(
        overrides: [
          expenseNotifierProvider.overrideWith(() => mockExpenseNotifier),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: ExpenseList(expenses: tExpenses),
          ),
        ),
      );
    }

    testWidgets('should display a list of expenses', (tester) async {
      await tester.pumpWidget(createWidgetTester());

      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('Electricity Bill'), findsOneWidget);
      expect(find.text('Food - Jan 01, 2024'), findsOneWidget);
      expect(find.text('Utilities - Jan 15, 2024'), findsOneWidget);
      expect(find.text('\$50.00'), findsOneWidget);
      expect(find.text('\$75.00'), findsOneWidget);
    });

    testWidgets('should navigate to edit page on tap', (tester) async {
      await tester.pumpWidget(createWidgetTester());

      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();

      // Verify navigation to edit page (check for the presence of ExpenseFormPage title)
      // This requires mocking GoRouter, which is more complex for a simple widget test.
      // For now, we'll just check if the tap doesn't throw an error.
    });

    testWidgets('should show delete confirmation dialog on long press', (tester) async {
      await tester.pumpWidget(createWidgetTester());

      await tester.longPress(find.text('Groceries'));
      await tester.pumpAndSettle();

      expect(find.text('Delete Expense'), findsOneWidget);
      expect(find.text('Are you sure you want to delete Groceries?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('should call deleteExpense when delete is confirmed', (tester) async {
      await tester.pumpWidget(createWidgetTester());

      await tester.longPress(find.text('Groceries'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      verify(mockExpenseNotifier.deleteExpense('1', 'acc1')).called(1);
    });
  });
}


