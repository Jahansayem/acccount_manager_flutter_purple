import 'package:account_manager/domain/entities/user_entity.dart';

/// Authentication repository interface defining the contract for authentication operations
abstract class AuthRepository {
  /// Stream of authentication state changes
  Stream<UserEntity?> get authStateChanges;

  /// Get the currently authenticated user
  UserEntity? get currentUser;

  /// Sign up a new user with email and password
  /// 
  /// Returns the created user entity on success
  /// Throws [AuthException] on failure
  Future<UserEntity> signUp({
    required String email,
    required String password,
    String? name,
  });

  /// Sign in an existing user with email and password
  /// 
  /// Returns the authenticated user entity on success
  /// Throws [AuthException] on failure
  Future<UserEntity> signIn({
    required String email,
    required String password,
  });

  /// Sign out the current user
  /// 
  /// Throws [AuthException] on failure
  Future<void> signOut();

  /// Send password reset email to the specified email address
  /// 
  /// Throws [AuthException] on failure
  Future<void> resetPassword({required String email});

  /// Update user profile information
  /// 
  /// Returns the updated user entity on success
  /// Throws [AuthException] on failure
  Future<UserEntity> updateProfile({
    String? name,
    String? avatarUrl,
  });

  /// Delete the current user account
  /// 
  /// Throws [AuthException] on failure
  Future<void> deleteAccount();
}

/// Exception thrown when authentication operations fail
class AuthException implements Exception {
  /// Creates an authentication exception
  const AuthException(this.message, [this.code]);

  /// Human-readable error message
  final String message;

  /// Optional error code for programmatic handling
  final String? code;

  @override
  String toString() => 'AuthException: $message${code != null ? ' ($code)' : ''}';
}

