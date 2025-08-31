import 'package:account_manager/domain/entities/user_entity.dart';
import 'package:account_manager/domain/repositories/auth_repository.dart';

/// Use case for user registration/sign up
class SignUpUseCase {
  /// Creates a sign up use case
  const SignUpUseCase(this._authRepository);

  final AuthRepository _authRepository;

  /// Execute the sign up operation
  /// 
  /// [email] - User's email address (required)
  /// [password] - User's password (required)
  /// [name] - User's display name (optional)
  /// 
  /// Returns the created user entity on success
  /// Throws [AuthException] on failure
  /// Throws [ArgumentError] for invalid input
  Future<UserEntity> call({
    required String email,
    required String password,
    String? name,
  }) async {
    // Validate input
    if (email.trim().isEmpty) {
      throw ArgumentError('Email cannot be empty');
    }
    
    if (!_isValidEmail(email)) {
      throw ArgumentError('Invalid email format');
    }
    
    if (password.length < 6) {
      throw ArgumentError('Password must be at least 6 characters long');
    }
    
    // Execute sign up
    return await _authRepository.signUp(
      email: email.trim().toLowerCase(),
      password: password,
      name: name?.trim(),
    );
  }

  /// Validate email format using a simple regex
  bool _isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email);
  }
}

