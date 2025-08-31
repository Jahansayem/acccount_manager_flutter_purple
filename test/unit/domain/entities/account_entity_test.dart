import 'package:flutter_test/flutter_test.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/entities/platform_entity.dart';

void main() {
  group('AccountEntity', () {
    const testId = 'test-account-id';
    const testEmail = 'test@netflix.com';
    final testPurchaseDate = DateTime(2024, 1, 1);
    final testExpiryDate = DateTime(2024, 12, 31);
    const testAmount = 1200.0;
    
    final testPlatform = PlatformEntity(
      id: 'platform-id',
      name: 'Netflix',
      iconType: IconType.emoji,
      iconData: '🎬',
    );

    test('should create account entity with required fields', () {
      // Arrange & Act
      final account = AccountEntity(
        id: testId,
        email: testEmail,
        accountType: AccountType.private,
        purchaseDate: testPurchaseDate,
        expiryDate: testExpiryDate,
        totalAmount: testAmount,
      );

      // Assert
      expect(account.id, testId);
      expect(account.email, testEmail);
      expect(account.accountType, AccountType.private);
      expect(account.purchaseDate, testPurchaseDate);
      expect(account.expiryDate, testExpiryDate);
      expect(account.totalAmount, testAmount);
      expect(account.maxCustomers, 8);
      expect(account.currency, 'BDT');
      expect(account.status, AccountStatus.active);
    });

    test('should create account entity with all fields', () {
      // Arrange & Act
      final account = AccountEntity(
        id: testId,
        email: testEmail,
        platform: testPlatform,
        accountType: AccountType.shared,
        maxCustomers: 6,
        purchaseDate: testPurchaseDate,
        expiryDate: testExpiryDate,
        totalAmount: testAmount,
        currency: 'USD',
        status: AccountStatus.inactive,
        loginInstructions: 'Use VPN',
        notes: 'Test notes',
      );

      // Assert
      expect(account.platform, testPlatform);
      expect(account.accountType, AccountType.shared);
      expect(account.maxCustomers, 6);
      expect(account.currency, 'USD');
      expect(account.status, AccountStatus.inactive);
      expect(account.loginInstructions, 'Use VPN');
      expect(account.notes, 'Test notes');
    });

    group('expiry calculations', () {
      test('should calculate days remaining correctly for future expiry', () {
        // Arrange
        final futureDate = DateTime.now().add(const Duration(days: 10));
        final account = AccountEntity(
          id: testId,
          email: testEmail,
          accountType: AccountType.private,
          purchaseDate: testPurchaseDate,
          expiryDate: futureDate,
          totalAmount: testAmount,
        );

        // Act & Assert
        expect(account.daysRemaining, greaterThanOrEqualTo(9));
        expect(account.daysRemaining, lessThanOrEqualTo(10));
        expect(account.isExpired, false);
        expect(account.isExpiringSoon, false);
        expect(account.expiryPriority, ExpiryPriority.active);
      });

      test('should identify expired account', () {
        // Arrange
        final pastDate = DateTime.now().subtract(const Duration(days: 1));
        final account = AccountEntity(
          id: testId,
          email: testEmail,
          accountType: AccountType.private,
          purchaseDate: testPurchaseDate,
          expiryDate: pastDate,
          totalAmount: testAmount,
        );

        // Act & Assert
        expect(account.daysRemaining, 0);
        expect(account.isExpired, true);
        expect(account.isExpiringSoon, false);
        expect(account.expiryPriority, ExpiryPriority.expired);
      });

      test('should identify expiring soon account', () {
        // Arrange
        final soonDate = DateTime.now().add(const Duration(days: 2));
        final account = AccountEntity(
          id: testId,
          email: testEmail,
          accountType: AccountType.private,
          purchaseDate: testPurchaseDate,
          expiryDate: soonDate,
          totalAmount: testAmount,
        );

        // Act & Assert
        expect(account.daysRemaining, greaterThanOrEqualTo(1));
        expect(account.daysRemaining, lessThanOrEqualTo(2));
        expect(account.isExpired, false);
        expect(account.isExpiringSoon, true);
        expect(account.expiryPriority, ExpiryPriority.expiringSoon);
      });
    });

    test('should support equality comparison', () {
      // Arrange
      final account1 = AccountEntity(
        id: testId,
        email: testEmail,
        accountType: AccountType.private,
        purchaseDate: testPurchaseDate,
        expiryDate: testExpiryDate,
        totalAmount: testAmount,
      );

      final account2 = AccountEntity(
        id: testId,
        email: testEmail,
        accountType: AccountType.private,
        purchaseDate: testPurchaseDate,
        expiryDate: testExpiryDate,
        totalAmount: testAmount,
      );

      final account3 = AccountEntity(
        id: 'different-id',
        email: testEmail,
        accountType: AccountType.private,
        purchaseDate: testPurchaseDate,
        expiryDate: testExpiryDate,
        totalAmount: testAmount,
      );

      // Act & Assert
      expect(account1, equals(account2));
      expect(account1, isNot(equals(account3)));
      expect(account1.hashCode, equals(account2.hashCode));
    });

    test('should support copyWith functionality', () {
      // Arrange
      final originalAccount = AccountEntity(
        id: testId,
        email: testEmail,
        accountType: AccountType.private,
        purchaseDate: testPurchaseDate,
        expiryDate: testExpiryDate,
        totalAmount: testAmount,
      );

      // Act
      final updatedAccount = originalAccount.copyWith(
        email: 'updated@example.com',
        status: AccountStatus.inactive,
      );

      // Assert
      expect(updatedAccount.id, testId);
      expect(updatedAccount.email, 'updated@example.com');
      expect(updatedAccount.status, AccountStatus.inactive);
      expect(updatedAccount.accountType, AccountType.private);
      expect(updatedAccount.totalAmount, testAmount);
    });

    test('should provide meaningful string representation', () {
      // Arrange
      final account = AccountEntity(
        id: testId,
        email: testEmail,
        accountType: AccountType.shared,
        purchaseDate: testPurchaseDate,
        expiryDate: testExpiryDate,
        totalAmount: testAmount,
        status: AccountStatus.active,
      );

      // Act
      final stringRepresentation = account.toString();

      // Assert
      expect(stringRepresentation, contains(testId));
      expect(stringRepresentation, contains(testEmail));
      expect(stringRepresentation, contains('shared'));
      expect(stringRepresentation, contains('active'));
    });
  });
}

