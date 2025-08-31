import 'package:account_manager/domain/entities/user_entity.dart';
import 'package:account_manager/domain/repositories/auth_repository.dart';

/// Use case for user authentication/sign in
class SignInUseCase {
  /// Creates a sign in use case
  const SignInUseCase(this._authRepository);

  final AuthRepository _authRepository;

  /// Execute the sign in operation
  ///
  /// [email] - User's email address (required)
  /// [password] - User's password (required)
  ///
  /// Returns the authenticated user entity on success
  /// Throws [AuthException] on failure
  /// Throws [ArgumentError] for invalid input
  Future<UserEntity> call({
    required String email,
    required String password,
  }) async {
    // ignore: avoid_print
    print('[SIGNIN_USECASE] Starting sign in for email: $email');

    // Validate input
    if (email.trim().isEmpty) {
      // ignore: avoid_print
      print('[SIGNIN_USECASE] Email is empty');
      throw ArgumentError('Email cannot be empty');
    }

    if (!_isValidEmail(email)) {
      // ignore: avoid_print
      print('[SIGNIN_USECASE] Invalid email format: $email');
      throw ArgumentError('Invalid email format');
    }

    if (password.isEmpty) {
      // ignore: avoid_print
      print('[SIGNIN_USECASE] Password is empty');
      throw ArgumentError('Password cannot be empty');
    }

    // ignore: avoid_print
    print('[SIGNIN_USECASE] Input validation passed');
    final cleanEmail = email.trim().toLowerCase();
    // ignore: avoid_print
    print('[SIGNIN_USECASE] Calling repository signIn with email: $cleanEmail');

    try {
      // Execute sign in
      final user = await _authRepository.signIn(
        email: cleanEmail,
        password: password,
      );
      // ignore: avoid_print
      print('[SIGNIN_USECASE] Repository returned user: $user');
      // ignore: avoid_print
      print('[SIGNIN_USECASE] User ID: ${user.id}');
      return user;
    } catch (e, stackTrace) {
      // ignore: avoid_print
      print('[SIGNIN_USECASE] Repository signIn failed: $e');
      // ignore: avoid_print
      print('[SIGNIN_USECASE] StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// Validate email format using a simple regex
  bool _isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email);
  }
}

