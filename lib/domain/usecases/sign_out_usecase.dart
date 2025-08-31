import 'package:account_manager/domain/repositories/auth_repository.dart';

/// Use case for user sign out
class SignOutUseCase {
  /// Creates a sign out use case
  const SignOutUseCase(this._authRepository);

  final AuthRepository _authRepository;

  /// Execute the sign out operation
  /// 
  /// Throws [AuthException] on failure
  Future<void> call() async {
    await _authRepository.signOut();
  }
}

