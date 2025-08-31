import 'package:account_manager/data/datasources/auth_remote_datasource.dart';
import 'package:account_manager/domain/entities/user_entity.dart';
import 'package:account_manager/domain/repositories/auth_repository.dart';

/// Implementation of [AuthRepository] using remote data source
class AuthRepositoryImpl implements AuthRepository {
  /// Creates an authentication repository implementation
  const AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Stream<UserEntity?> get authStateChanges {
    return _remoteDataSource.authStateChanges
        .map((userModel) => userModel?.toEntity());
  }

  @override
  UserEntity? get currentUser {
    return _remoteDataSource.currentUser?.toEntity();
  }

  @override
  Future<UserEntity> signUp({
    required String email,
    required String password,
    String? name,
  }) async {
    final userModel = await _remoteDataSource.signUp(
      email: email,
      password: password,
      name: name,
    );
    return userModel.toEntity();
  }

  @override
  Future<UserEntity> signIn({
    required String email,
    required String password,
  }) async {
    print('🏪 AUTH_REPO: Starting signIn for email: $email');
    
    try {
      print('🏪 AUTH_REPO: Calling remote data source signIn...');
      final userModel = await _remoteDataSource.signIn(
        email: email,
        password: password,
      );
      print('🏪 AUTH_REPO: Remote data source returned userModel: $userModel');
      
      final userEntity = userModel.toEntity();
      print('🏪 AUTH_REPO: Converted to entity: $userEntity');
      print('🏪 AUTH_REPO: Entity ID: ${userEntity.id}');
      
      return userEntity;
    } catch (e, stackTrace) {
      print('❌ AUTH_REPO: Remote data source signIn failed: $e');
      print('❌ AUTH_REPO: StackTrace: $stackTrace');
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    await _remoteDataSource.signOut();
  }

  @override
  Future<void> resetPassword({required String email}) async {
    await _remoteDataSource.resetPassword(email: email);
  }

  @override
  Future<UserEntity> updateProfile({
    String? name,
    String? avatarUrl,
  }) async {
    final userModel = await _remoteDataSource.updateProfile(
      name: name,
      avatarUrl: avatarUrl,
    );
    return userModel.toEntity();
  }

  @override
  Future<void> deleteAccount() async {
    await _remoteDataSource.deleteAccount();
  }
}

