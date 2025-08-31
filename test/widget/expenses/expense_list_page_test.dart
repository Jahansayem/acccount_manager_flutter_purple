import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';
import 'package:account_manager/domain/entities/expense_entity.dart';
import 'package:account_manager/presentation/pages/expenses/expense_list_page.dart';
import 'package:account_manager/presentation/providers/expense_provider.dart';

// A mock for GoRouter to test navigation
class MockGoRouter extends Mock implements GoRouter {}

void main() {
  group('ExpenseListPage', () {
    final mockExpenses = [
      ExpenseEntity(
        id: '1',
        accountId: 'acc1',
        amount: 50.0,
        category: 'Food',
        date: DateTime.now(),
        description: 'Lunch',
      ),
      ExpenseEntity(
        id: '2',
        accountId: 'acc1',
        amount: 20.0,
        category: 'Transport',
        date: DateTime.now(),
        description: 'Bus fare',
      ),
    ];

    testWidgets('should display expenses when data is available', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            expensesByAccountIdProvider('acc1').overrideWith((ref) => AsyncValue.data(mockExpenses)),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                return ExpenseListPage(accountId: 'acc1');
              },
            ),
          ),
        ),
      );

      expect(find.text('Expenses'), findsOneWidget);
      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('Bus fare'), findsOneWidget);
      expect(find.byType(ListTile), findsNWidgets(mockExpenses.length));
    });

    testWidgets('should display loading indicator when expenses are loading', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            expensesByAccountIdProvider('acc1').overrideWith((ref) => const AsyncValue.loading()),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                return ExpenseListPage(accountId: 'acc1');
              },
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should display error message when there is an error', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            expensesByAccountIdProvider('acc1').overrideWith((ref) => AsyncValue.error('Failed to load expenses', StackTrace.current)),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                return ExpenseListPage(accountId: 'acc1');
              },
            ),
          ),
        ),
      );

      expect(find.text('Error: Failed to load expenses'), findsOneWidget);
    });

    testWidgets('should display message when no expenses are recorded', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            expensesByAccountIdProvider('acc1').overrideWith((ref) => AsyncValue.data([])),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                return ExpenseListPage(accountId: 'acc1');
              },
            ),
          ),
        ),
      );

      expect(find.text('No expenses recorded yet.'), findsOneWidget);
    });

    testWidgets('should navigate to expense form page when add button is pressed', (tester) async {
      final mockRouter = MockGoRouter();
      when(mockRouter.go(any, extra: anyNamed('extra'))).thenReturn(null);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            expensesByAccountIdProvider('acc1').overrideWith((ref) => AsyncValue.data(mockExpenses)),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, state) => ExpenseListPage(accountId: 'acc1'),
                ),
                GoRoute(
                  path: '/expenses/create',
                  builder: (context, state) => const Text('Expense Form Page'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(find.text('Expense Form Page'), findsOneWidget);
    });
  });
}


