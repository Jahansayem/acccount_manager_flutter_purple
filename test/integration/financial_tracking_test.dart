import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/main.dart';
import 'package:account_manager/core/services/supabase_service.dart';
import 'package:account_manager/presentation/pages/auth/login_page.dart';
import 'package:account_manager/presentation/pages/expenses/expense_list_page.dart';
import 'package:account_manager/presentation/pages/accounts/accounts_page.dart';
import 'package:account_manager/presentation/pages/reports/reports_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Financial Tracking Integration Tests', () {
    setUpAll(() async {
      await SupabaseService.initialize();
      // Ensure a user is logged in for integration tests
      // This is a simplified login for testing purposes. In a real app, you'd handle user registration/login flow.
      try {
        await Supabase.instance.client.auth.signInWithPassword(
          email: 'test@example.com',
          password: 'password',
        );
      } catch (e) {
        // If user doesn't exist, sign up and then sign in
        await Supabase.instance.client.auth.signUp(
          email: 'test@example.com',
          password: 'password',
        );
        await Supabase.instance.client.auth.signInWithPassword(
          email: 'test@example.com',
          password: 'password',
        );
      }
    });

    tearDownAll(() async {
      await Supabase.instance.client.auth.signOut();
    });

    testWidgets('Verify expense creation and listing', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: MyApp()));
      await tester.pumpAndSettle();

      // Navigate to AccountsPage after login
      expect(find.byType(AccountsPage), findsOneWidget);

      // Assuming there's at least one account to navigate to its expenses
      // Tap on the first account card to go to its detail page
      await tester.tap(find.byKey(const Key('account_card_0')));
      await tester.pumpAndSettle();

      // Navigate to Expenses page from AccountDetailPage
      await tester.tap(find.byKey(const Key('view_expenses_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ExpenseListPage), findsOneWidget);

      // Simulate adding an expense
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'Description'), 'Integration Test Expense');
      await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '123.45');

      // Select category
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Food').last); // Assuming 'Food' is an option
      await tester.pumpAndSettle();

      // Select date (assuming current date is fine for now)
      // await tester.tap(find.textContaining('Date:'));
      // await tester.pumpAndSettle();
      // await tester.tap(find.text('OK')); // Tap OK on date picker
      // await tester.pumpAndSettle();

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Verify expense is listed
      expect(find.text('Integration Test Expense'), findsOneWidget);
      expect(find.text('123.45'), findsOneWidget);
    });

    testWidgets('Verify expense update', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: MyApp()));
      await tester.pumpAndSettle();

      // Navigate to AccountsPage after login
      expect(find.byType(AccountsPage), findsOneWidget);

      // Assuming there's at least one account to navigate to its expenses
      // Tap on the first account card to go to its detail page
      await tester.tap(find.byKey(const Key('account_card_0')));
      await tester.pumpAndSettle();

      // Navigate to Expenses page from AccountDetailPage
      await tester.tap(find.byKey(const Key('view_expenses_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ExpenseListPage), findsOneWidget);

      // Find the expense created in the previous test (or create a new one if running individually)
      // For simplicity, we'll assume it's the first item in the list.
      // In a real scenario, you might want to create a unique expense for this test.
      await tester.tap(find.text('Integration Test Expense'));
      await tester.pumpAndSettle();

      // Update the expense
      await tester.enterText(find.widgetWithText(TextFormField, 'Description'), 'Updated Integration Test Expense');
      await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '200.00');

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      // Verify the updated expense is listed
      expect(find.text('Updated Integration Test Expense'), findsOneWidget);
      expect(find.text('200.00'), findsOneWidget);
    });

    testWidgets('Verify expense deletion', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: MyApp()));
      await tester.pumpAndSettle();

      // Navigate to AccountsPage after login
      expect(find.byType(AccountsPage), findsOneWidget);

      // Assuming there's at least one account to navigate to its expenses
      // Tap on the first account card to go to its detail page
      await tester.tap(find.byKey(const Key('account_card_0')));
      await tester.pumpAndSettle();

      // Navigate to Expenses page from AccountDetailPage
      await tester.tap(find.byKey(const Key('view_expenses_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ExpenseListPage), findsOneWidget);

      // Find the expense to delete (e.g., the updated one)
      // Tap and hold to reveal delete option (assuming a long press or swipe to delete)
      // For now, we'll assume a simple tap on a delete icon next to the item.
      // This requires the ExpenseList widget to have a delete button/icon.
      // If not, we'd need to modify the UI first.

      // Assuming there's a delete icon next to the 'Updated Integration Test Expense'
      // This will need to be adjusted based on the actual UI implementation.
      await tester.tap(find.byIcon(Icons.delete).first); // Tap the first delete icon found
      await tester.pumpAndSettle();

      // Verify the expense is no longer listed
      expect(find.text('Updated Integration Test Expense'), findsNothing);
    });

    testWidgets('Verify reports page data', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: MyApp()));
      await tester.pumpAndSettle();

      // Navigate to Reports page
      await tester.tap(find.byIcon(Icons.bar_chart)); // Assuming a chart icon for reports
      await tester.pumpAndSettle();

      expect(find.byType(ReportsPage), findsOneWidget);
      expect(find.text('Financial Reports'), findsOneWidget);

      // Verify KPI cards
      expect(find.text('Total Income'), findsOneWidget);
      expect(find.text('Total Expenses'), findsOneWidget);

      // Verify charts are present (check for text that indicates chart data)
      expect(find.text('Expenses by Category'), findsOneWidget);
      expect(find.text('Income by Customer'), findsOneWidget);

      // You might need to add more specific checks here based on expected data
      // For example, if you know there should be a specific income/expense amount:
      // expect(find.textContaining('\$'), findsAtLeastNWidgets(2));
    });
  });
}


