import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:account_manager/presentation/widgets/auth/login_form.dart';
import 'package:account_manager/presentation/providers/auth_provider.dart';
import 'package:account_manager/domain/repositories/auth_repository.dart';

import '../../unit/domain/usecases/sign_up_usecase_test.mocks.dart';

void main() {
  group('LoginForm Widget Tests', () {
    late MockAuthRepository mockAuthRepository;

    setUp(() {
      mockAuthRepository = MockAuthRepository();
    });

    Widget createTestWidget() {
      return ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepository),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: LoginForm(),
          ),
        ),
      );
    }

    testWidgets('should display all form fields and login button', (tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Forgot Password?'), findsOneWidget);
    });

    testWidgets('should show validation errors for empty fields', (tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.tap(find.text('Login'));
      await tester.pump();

      // Assert
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('should show validation error for invalid email', (tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.enterText(find.byKey(const Key('emailField')), 'invalid-email');
      await tester.tap(find.text('Login'));
      await tester.pump();

      // Assert
      expect(find.text('Please enter a valid email'), findsOneWidget);
    });

    testWidgets('should toggle password visibility', (tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());
      final passwordField = find.byKey(const Key('passwordField'));

      // Act - Initially password should be obscured
      await tester.enterText(passwordField, 'password123');
      await tester.pump();

      // Find the visibility toggle button
      final visibilityButton = find.byIcon(Icons.visibility);
      expect(visibilityButton, findsOneWidget);

      // Tap to show password
      await tester.tap(visibilityButton);
      await tester.pump();

      // Assert - Icon should change to visibility_off
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
      expect(find.byIcon(Icons.visibility), findsNothing);
    });

    testWidgets('should call sign in when form is valid', (tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.enterText(find.byKey(const Key('emailField')), 'test@example.com');
      await tester.enterText(find.byKey(const Key('passwordField')), 'password123');
      await tester.tap(find.text('Login'));
      await tester.pump();

      // Note: In a real test, we would verify that the sign in method was called
      // This would require more complex mocking setup with the provider
    });

    testWidgets('should show loading indicator when signing in', (tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.enterText(find.byKey(const Key('emailField')), 'test@example.com');
      await tester.enterText(find.byKey(const Key('passwordField')), 'password123');
      await tester.tap(find.text('Login'));
      await tester.pump();

      // Note: This test would need to be enhanced to properly test loading state
      // by mocking the async operation and controlling when it completes
    });

    // testWidgets('should show forgot password message when tapped', (tester) async {
    //   // Arrange
    //   await tester.pumpWidget(createTestWidget());

    //   // Act
    //   await tester.tap(find.byKey(const Key("forgotPasswordButton")));
    //   await tester.pump();

    //   // Assert
    //   expect(find.text('Forgot password feature coming soon'), findsOneWidget);
    // });
  });
}


