import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:account_manager/core/services/supabase_service.dart';
import 'package:account_manager/data/models/user_model.dart';
import 'package:account_manager/domain/repositories/auth_repository.dart' as domain;

/// Remote data source for authentication operations using Supabase
abstract class AuthRemoteDataSource {
  /// Stream of authentication state changes
  Stream<UserModel?> get authStateChanges;

  /// Get the currently authenticated user
  UserModel? get currentUser;

  /// Sign up a new user with email and password
  Future<UserModel> signUp({
    required String email,
    required String password,
    String? name,
  });

  /// Sign in an existing user with email and password
  Future<UserModel> signIn({
    required String email,
    required String password,
  });

  /// Sign out the current user
  Future<void> signOut();

  /// Send password reset email
  Future<void> resetPassword({required String email});

  /// Update user profile information
  Future<UserModel> updateProfile({
    String? name,
    String? avatarUrl,
  });

  /// Delete the current user account
  Future<void> deleteAccount();
}

/// Implementation of [AuthRemoteDataSource] using Supabase
class SupabaseAuthRemoteDataSource implements AuthRemoteDataSource {
  /// Creates a Supabase authentication remote data source
  const SupabaseAuthRemoteDataSource();

  SupabaseClient get _client => SupabaseService.client;

  @override
  Stream<UserModel?> get authStateChanges {
    return _client.auth.onAuthStateChange.map((authState) {
      // ignore: avoid_print
      print('[AUTH_STREAM] 🔔 onAuthStateChange: event=${authState.event} | hasSession=${authState.session != null}');
      final user = authState.session?.user;
      if (user == null) {
        print('[AUTH_STREAM] 🔔 No user in session, returning null');
        return null;
      }
      
      // ignore: avoid_print
      print('[AUTH_STREAM] New session user: id=${user.id} email=${user.email}');
      return UserModel(
        id: user.id,
        email: user.email ?? '',
        name: user.userMetadata?['name'] as String?,
        avatarUrl: user.userMetadata?['avatar_url'] as String?,
        emailConfirmed: user.emailConfirmedAt != null,
        createdAt: user.createdAt != null ? DateTime.parse(user.createdAt!) : null,
        lastSignInAt: user.lastSignInAt != null ? DateTime.parse(user.lastSignInAt!) : null,
      );
    });
  }

  @override
  UserModel? get currentUser {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    
    return UserModel(
      id: user.id,
      email: user.email ?? '',
      name: user.userMetadata?['name'] as String?,
      avatarUrl: user.userMetadata?['avatar_url'] as String?,
      emailConfirmed: user.emailConfirmedAt != null,
      createdAt: user.createdAt != null ? DateTime.parse(user.createdAt!) : null,
      lastSignInAt: user.lastSignInAt != null ? DateTime.parse(user.lastSignInAt!) : null,
    );
  }

  @override
  Future<UserModel> signUp({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: name != null ? {'name': name} : null,
      );

      if (response.user == null) {
        throw const domain.AuthException('Sign up failed: No user returned');
      }

      final user = response.user!;
      return UserModel(
        id: user.id,
        email: user.email ?? email,
        name: name,
        emailConfirmed: user.emailConfirmedAt != null,
        createdAt: user.createdAt != null ? DateTime.parse(user.createdAt!) : null,
        lastSignInAt: user.lastSignInAt != null ? DateTime.parse(user.lastSignInAt!) : null,
      );
    } on domain.AuthException {
      rethrow;
    } catch (e) {
      throw domain.AuthException('Sign up failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    print('📡 SUPABASE_AUTH: Starting signIn for email: $email');
    print('📡 SUPABASE_AUTH: Supabase client initialized: ${_client != null}');
    
    try {
      print('📡 SUPABASE_AUTH: Calling _client.auth.signInWithPassword...');
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      print('📡 SUPABASE_AUTH: Supabase response received');
      print('📡 SUPABASE_AUTH: Response user: ${response.user}');
      print('📡 SUPABASE_AUTH: Response session: ${response.session}');
      print('📡 SUPABASE_AUTH: Session access_token: ${response.session?.accessToken?.substring(0, 20)}...');
      print('📡 SUPABASE_AUTH: Session expires_at: ${response.session?.expiresAt}');

      if (response.user == null) {
        print('❌ SUPABASE_AUTH: No user returned in response');
        throw const domain.AuthException('Sign in failed: No user returned');
      }

      final user = response.user!;
      print('✅ SUPABASE_AUTH: User found - ID: ${user.id}, Email: ${user.email}');
      
      final userModel = UserModel(
        id: user.id,
        email: user.email ?? email,
        name: user.userMetadata?['name'] as String?,
        avatarUrl: user.userMetadata?['avatar_url'] as String?,
        emailConfirmed: user.emailConfirmedAt != null,
        createdAt: user.createdAt != null ? DateTime.parse(user.createdAt!) : null,
        lastSignInAt: user.lastSignInAt != null ? DateTime.parse(user.lastSignInAt!) : null,
      );
      
      print('✅ SUPABASE_AUTH: Created UserModel: $userModel');
      return userModel;
    } on domain.AuthException catch (e) {
      print('❌ SUPABASE_AUTH: AuthException: ${e.message}');
      rethrow;
    } catch (e) {
      print('❌ SUPABASE_AUTH: Unexpected error: $e');
      print('❌ SUPABASE_AUTH: Error type: ${e.runtimeType}');
      throw domain.AuthException('Sign in failed: ${e.toString()}');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw domain.AuthException('Sign out failed: ${e.toString()}');
    }
  }

  @override
  Future<void> resetPassword({required String email}) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw domain.AuthException('Password reset failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> updateProfile({
    String? name,
    String? avatarUrl,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      final response = await _client.auth.updateUser(
        UserAttributes(data: updates),
      );

      if (response.user == null) {
        throw const domain.AuthException('Profile update failed: No user returned');
      }

      final user = response.user!;
      return UserModel(
        id: user.id,
        email: user.email ?? '',
        name: user.userMetadata?['name'] as String?,
        avatarUrl: user.userMetadata?['avatar_url'] as String?,
        emailConfirmed: user.emailConfirmedAt != null,
        createdAt: user.createdAt != null ? DateTime.parse(user.createdAt!) : null,
        lastSignInAt: user.lastSignInAt != null ? DateTime.parse(user.lastSignInAt!) : null,
      );
    } on domain.AuthException {
      rethrow;
    } catch (e) {
      throw domain.AuthException('Profile update failed: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      // Note: Supabase doesn't have a direct delete user method in the client
      // This would typically be handled by a server-side function
      throw const domain.AuthException(
        'Account deletion not implemented',
        'NOT_IMPLEMENTED',
      );
    } catch (e) {
      throw domain.AuthException('Account deletion failed: ${e.toString()}');
    }
  }
}
