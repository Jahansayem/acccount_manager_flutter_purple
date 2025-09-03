import 'package:account_manager/core/utils/result.dart';
import 'package:account_manager/domain/entities/platform_entity.dart';

/// Repository interface for platform data operations
abstract class PlatformRepository {
  /// Get all platforms for the current user
  Future<Result<List<PlatformEntity>>> getPlatforms();

  /// Get a platform by ID
  Future<Result<PlatformEntity?>> getPlatformById(String id);

  /// Create a new platform
  Future<Result<PlatformEntity>> createPlatform(PlatformEntity platform);

  /// Update an existing platform
  Future<Result<PlatformEntity>> updatePlatform(PlatformEntity platform);

  /// Delete a platform
  Future<Result<void>> deletePlatform(String id);

  /// Reset to default platforms
  Future<Result<List<PlatformEntity>>> resetToDefaultPlatforms();

  /// Sync platforms between local and remote storage
  Future<Result<List<PlatformEntity>>> syncPlatforms();
}