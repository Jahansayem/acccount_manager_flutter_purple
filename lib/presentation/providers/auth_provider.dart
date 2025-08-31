import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/data/datasources/auth_remote_datasource.dart';
import 'package:account_manager/data/repositories/auth_repository_impl.dart';
import 'package:account_manager/domain/entities/user_entity.dart';
import 'package:account_manager/domain/repositories/auth_repository.dart';
import 'package:account_manager/domain/usecases/sign_in_usecase.dart';
import 'package:account_manager/domain/usecases/sign_out_usecase.dart';
import 'package:account_manager/domain/usecases/sign_up_usecase.dart';

/// Provider for authentication remote data source
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return const SupabaseAuthRemoteDataSource();
});

/// Provider for authentication repository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  return AuthRepositoryImpl(remoteDataSource);
});

/// Provider for sign up use case
final signUpUseCaseProvider = Provider<SignUpUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return SignUpUseCase(repository);
});

/// Provider for sign in use case
final signInUseCaseProvider = Provider<SignInUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return SignInUseCase(repository);
});

/// Provider for sign out use case
final signOutUseCaseProvider = Provider<SignOutUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return SignOutUseCase(repository);
});

/// Provider for current user stream
final authStateProvider = StreamProvider<UserEntity?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges;
});

/// Provider for current user (synchronous)
final currentUserProvider = Provider<UserEntity?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.currentUser;
});

/// Authentication state notifier for managing authentication operations
class AuthNotifier extends StateNotifier<AsyncValue<UserEntity?>> {
  /// Creates an authentication notifier
  AuthNotifier(this._ref) : super(const AsyncValue.loading()) {
    // Initialize with current user state
    _initializeAuthState();
  }

  final Ref _ref;

  AuthRepository get _authRepository => _ref.read(authRepositoryProvider);
  SignUpUseCase get _signUpUseCase => _ref.read(signUpUseCaseProvider);
  SignInUseCase get _signInUseCase => _ref.read(signInUseCaseProvider);
  SignOutUseCase get _signOutUseCase => _ref.read(signOutUseCaseProvider);

  void _initializeAuthState() {
    final currentUser = _authRepository.currentUser;
    // ignore: avoid_print
    print('[AUTH_INIT] Current user at startup: '
        '${currentUser != null ? currentUser.email : 'none'}');
    print('[AUTH_INIT] Setting initial state to: $currentUser');
    state = AsyncValue.data(currentUser);
    
    // Listen to auth state changes
    print('[AUTH_INIT] Setting up auth state stream listener...');
    _authRepository.authStateChanges.listen((user) {
      print('[AUTH_STREAM] ⚡ Auth state changed to user: ${user?.email ?? 'null'}');
      print('[AUTH_STREAM] ⚡ User ID: ${user?.id}');
      print('[AUTH_STREAM] ⚡ Updating AuthNotifier state...');
      state = AsyncValue.data(user);
      print('[AUTH_STREAM] ⚡ State updated. New state: $state');
    });
    print('[AUTH_INIT] Stream listener setup complete');
  }

  /// Sign up a new user
  Future<void> signUp({
    required String email,
    required String password,
    String? name,
  }) async {
    state = const AsyncValue.loading();
    
    try {
      final user = await _signUpUseCase(
        email: email,
        password: password,
        name: name,
      );
      state = AsyncValue.data(user);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Sign in an existing user
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    print('🔐 AUTH_NOTIFIER: Starting signIn for email: $email');
    state = const AsyncValue.loading();
    print('🔐 AUTH_NOTIFIER: State set to loading');
    
    try {
      print('🔐 AUTH_NOTIFIER: Calling signInUseCase...');
      final user = await _signInUseCase(
        email: email,
        password: password,
      );
      print('🔐 AUTH_NOTIFIER: SignInUseCase returned user: $user');
      print('🔐 AUTH_NOTIFIER: User ID: ${user?.id}');
      print('🔐 AUTH_NOTIFIER: User Email: ${user?.email}');
      
      state = AsyncValue.data(user);
      print('🔐 AUTH_NOTIFIER: State set to data with user');
      print('🔐 AUTH_NOTIFIER: Current state after update: $state');
      print('🔐 AUTH_NOTIFIER: ✅ SignIn method completed successfully');
    } catch (error, stackTrace) {
      print('❌ AUTH_NOTIFIER: SignIn failed with error: $error');
      print('❌ AUTH_NOTIFIER: StackTrace: $stackTrace');
      state = AsyncValue.error(error, stackTrace);
      print('❌ AUTH_NOTIFIER: State set to error');
    }
  }

  /// Sign out the current user
  Future<void> signOut() async {
    try {
      await _signOutUseCase();
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Reset password for the given email
  Future<void> resetPassword({required String email}) async {
    try {
      await _authRepository.resetPassword(email: email);
    } catch (error) {
      // Handle error appropriately - could emit to a separate state
      rethrow;
    }
  }
}

/// Provider for authentication notifier
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<UserEntity?>>((ref) {
  return AuthNotifier(ref);
});

/// Convenience provider to check if user is authenticated
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authNotifierProvider);
  return authState.maybeWhen(
    data: (user) => user != null,
    orElse: () => false,
  );
});
