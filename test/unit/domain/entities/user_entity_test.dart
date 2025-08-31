import 'package:flutter_test/flutter_test.dart';
import 'package:account_manager/domain/entities/user_entity.dart';

void main() {
  group('UserEntity', () {
    const testId = 'test-user-id';
    const testEmail = 'test@example.com';
    const testName = 'Test User';
    const testAvatarUrl = 'https://example.com/avatar.jpg';
    final testCreatedAt = DateTime(2024, 1, 1);
    final testLastSignInAt = DateTime(2024, 1, 2);

    test('should create user entity with required fields', () {
      // Arrange & Act
      const user = UserEntity(
        id: testId,
        email: testEmail,
      );

      // Assert
      expect(user.id, testId);
      expect(user.email, testEmail);
      expect(user.name, isNull);
      expect(user.avatarUrl, isNull);
      expect(user.emailConfirmed, false);
      expect(user.createdAt, isNull);
      expect(user.lastSignInAt, isNull);
    });

    test('should create user entity with all fields', () {
      // Arrange & Act
      final user = UserEntity(
        id: testId,
        email: testEmail,
        name: testName,
        avatarUrl: testAvatarUrl,
        emailConfirmed: true,
        createdAt: testCreatedAt,
        lastSignInAt: testLastSignInAt,
      );

      // Assert
      expect(user.id, testId);
      expect(user.email, testEmail);
      expect(user.name, testName);
      expect(user.avatarUrl, testAvatarUrl);
      expect(user.emailConfirmed, true);
      expect(user.createdAt, testCreatedAt);
      expect(user.lastSignInAt, testLastSignInAt);
    });

    test('should support equality comparison', () {
      // Arrange
      final user1 = UserEntity(
        id: testId,
        email: testEmail,
        name: testName,
        createdAt: testCreatedAt,
      );

      final user2 = UserEntity(
        id: testId,
        email: testEmail,
        name: testName,
        createdAt: testCreatedAt,
      );

      final user3 = UserEntity(
        id: 'different-id',
        email: testEmail,
        name: testName,
        createdAt: testCreatedAt,
      );

      // Act & Assert
      expect(user1, equals(user2));
      expect(user1, isNot(equals(user3)));
      expect(user1.hashCode, equals(user2.hashCode));
      expect(user1.hashCode, isNot(equals(user3.hashCode)));
    });

    test('should provide meaningful string representation', () {
      // Arrange
      const user = UserEntity(
        id: testId,
        email: testEmail,
        name: testName,
        emailConfirmed: true,
      );

      // Act
      final stringRepresentation = user.toString();

      // Assert
      expect(stringRepresentation, contains(testId));
      expect(stringRepresentation, contains(testEmail));
      expect(stringRepresentation, contains(testName));
      expect(stringRepresentation, contains('true'));
    });
  });
}

