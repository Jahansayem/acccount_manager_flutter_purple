import 'package:account_manager/core/utils/result.dart';
import 'package:account_manager/domain/entities/platform_entity.dart';
import 'package:account_manager/domain/repositories/platform_repository.dart';
import 'package:account_manager/data/datasources/platform_local_datasource.dart';
import 'package:account_manager/data/datasources/platform_remote_datasource.dart';
import 'package:account_manager/core/utils/error_handler.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:uuid/uuid.dart';

/// Implementation of PlatformRepository
class PlatformRepositoryImpl implements PlatformRepository {
  final PlatformLocalDatasource _localDatasource;
  final PlatformRemoteDatasource _remoteDatasource;

  PlatformRepositoryImpl(this._localDatasource, this._remoteDatasource);

  @override
  Future<Result<List<PlatformEntity>>> getPlatforms() async {
    try {
      // Try to get from remote first (cloud sync)
      final remoteResult = await _remoteDatasource.getPlatforms();

      if (remoteResult.isSuccess) {
        final remotePlatforms = remoteResult.data!;
        // Cache to local storage
        await _localDatasource.cachePlatforms(remotePlatforms);
        return Result.success(remotePlatforms);
      }

      // Fallback to local storage if remote fails
      final localPlatforms = await _localDatasource.getPlatforms();
      return Result.success(localPlatforms);
    } catch (e) {
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  @override
  Future<Result<PlatformEntity?>> getPlatformById(String id) async {
    try {
      // Try remote first
      final remoteResult = await _remoteDatasource.getPlatformById(id);
      if (remoteResult.isSuccess && remoteResult.data != null) {
        return remoteResult;
      }

      // Fallback to local
      final localPlatform = await _localDatasource.getPlatformById(id);
      return Result.success(localPlatform);
    } catch (e) {
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  @override
  Future<Result<PlatformEntity>> createPlatform(PlatformEntity platform) async {
    try {
      // Generate UUID for new platform
      final newPlatform = platform.copyWith(
        id: const Uuid().v4(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save to local first (offline-first approach)
      await _localDatasource.createPlatform(newPlatform);

      // Try to sync to remote
      final remoteResult = await _remoteDatasource.createPlatform(newPlatform);

      if (remoteResult.isFailure) {
        // Mark as pending sync if remote fails
        await _localDatasource.markAsPendingSync(newPlatform.id);
      }

      return Result.success(newPlatform);
    } catch (e) {
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  @override
  Future<Result<PlatformEntity>> updatePlatform(PlatformEntity platform) async {
    try {
      final updatedPlatform = platform.copyWith(updatedAt: DateTime.now());

      // Update local first
      await _localDatasource.updatePlatform(updatedPlatform);

      // Try to sync to remote
      final remoteResult =
          await _remoteDatasource.updatePlatform(updatedPlatform);

      if (remoteResult.isFailure) {
        // Mark as pending sync if remote fails
        await _localDatasource.markAsPendingSync(updatedPlatform.id);
      }

      return Result.success(updatedPlatform);
    } catch (e) {
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  @override
  Future<Result<void>> deletePlatform(String id) async {
    try {
      // Delete from local first
      await _localDatasource.deletePlatform(id);

      // Try to delete from remote
      await _remoteDatasource.deletePlatform(id);

      return Result.success(null);
    } catch (e) {
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  @override
  Future<Result<List<PlatformEntity>>> resetToDefaultPlatforms() async {
    try {
      // Get default platforms
      final defaultPlatforms = _getDefaultPlatforms();

      // Clear existing platforms
      await _localDatasource.clearAllPlatforms();
      await _remoteDatasource.clearAllPlatforms();

      // Add default platforms
      for (final platform in defaultPlatforms) {
        await _localDatasource.createPlatform(platform);
        await _remoteDatasource.createPlatform(platform);
      }

      return Result.success(defaultPlatforms);
    } catch (e) {
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  @override
  Future<Result<List<PlatformEntity>>> syncPlatforms() async {
    try {
      // Get platforms from both sources
      final localPlatforms = await _localDatasource.getPlatforms();
      final remoteResult = await _remoteDatasource.getPlatforms();

      if (remoteResult.isSuccess) {
        final remotePlatforms = remoteResult.data!;

        // Sync logic: remote takes precedence for conflicts
        final mergedPlatforms =
            _mergePlatforms(localPlatforms, remotePlatforms);

        // Update local cache
        await _localDatasource.cachePlatforms(mergedPlatforms);

        return Result.success(mergedPlatforms);
      }

      // If remote fails, return local data
      return Result.success(localPlatforms);
    } catch (e) {
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  /// Merge local and remote platforms, giving precedence to remote data
  List<PlatformEntity> _mergePlatforms(
    List<PlatformEntity> local,
    List<PlatformEntity> remote,
  ) {
    final Map<String, PlatformEntity> mergedMap = {};

    // Add local platforms first
    for (final platform in local) {
      mergedMap[platform.id] = platform;
    }

    // Override with remote platforms (remote takes precedence)
    for (final platform in remote) {
      mergedMap[platform.id] = platform;
    }

    return mergedMap.values.toList();
  }

  /// Get default platforms to populate initially
  List<PlatformEntity> _getDefaultPlatforms() {
    return [
      PlatformEntity(
        id: const Uuid().v4(),
        name: 'Netflix',
        description: 'Streaming service',
        iconType: IconType.emoji,
        iconValue: '🎬',
        colorHex: '#E50914',
        createdAt: DateTime.now(),
      ),
      PlatformEntity(
        id: const Uuid().v4(),
        name: 'Spotify',
        description: 'Music streaming service',
        iconType: IconType.emoji,
        iconValue: '🎵',
        colorHex: '#1DB954',
        createdAt: DateTime.now(),
      ),
      PlatformEntity(
        id: const Uuid().v4(),
        name: 'Disney+',
        description: 'Disney streaming service',
        iconType: IconType.emoji,
        iconValue: '🏰',
        colorHex: '#113CCF',
        createdAt: DateTime.now(),
      ),
      PlatformEntity(
        id: const Uuid().v4(),
        name: 'YouTube Premium',
        description: 'YouTube premium service',
        iconType: IconType.emoji,
        iconValue: '📺',
        colorHex: '#FF0000',
        createdAt: DateTime.now(),
      ),
    ];
  }
}
