import 'package:account_manager/domain/entities/platform_entity.dart';
import 'package:account_manager/domain/repositories/platform_repository.dart';
import 'package:account_manager/data/repositories/platform_repository_impl.dart';
import 'package:account_manager/data/datasources/platform_local_datasource.dart';
import 'package:account_manager/data/datasources/platform_remote_datasource.dart';
import 'package:account_manager/core/services/supabase_service.dart';

/// Service for managing dynamic platform options
/// This is a high-level service that wraps the repository pattern for easier use
class PlatformService {
  static PlatformRepository? _repository;
  
  /// Get the platform repository instance
  static PlatformRepository get _platformRepository {
    if (_repository == null) {
      final localDatasource = PlatformLocalDatasource();
      final remoteDatasource = PlatformRemoteDatasource(SupabaseService.client);
      _repository = PlatformRepositoryImpl(localDatasource, remoteDatasource);
    }
    return _repository!;
  }
  
  /// Get all platform options
  static Future<List<PlatformEntity>> getPlatforms() async {
    try {
      final result = await _platformRepository.getPlatforms();
      if (result.isSuccess) {
        return result.data!;
      }
      
      print('⚠️ Error getting platforms: ${result.error}');
      return [];
    } catch (e) {
      print('⚠️ Exception getting platforms: $e');
      return [];
    }
  }
  
  /// Save platform options (batch update)
  static Future<void> savePlatforms(List<PlatformEntity> platforms) async {
    try {
      // This method is kept for backward compatibility
      // We'll update each platform individually
      for (final platform in platforms) {
        if (platform.id.isEmpty || platform.createdAt == null) {
          // New platform
          await _platformRepository.createPlatform(platform);
        } else {
          // Existing platform
          await _platformRepository.updatePlatform(platform);
        }
      }
    } catch (e) {
      print('⚠️ Error saving platforms: $e');
      rethrow;
    }
  }
  
  /// Add a new platform
  static Future<void> addPlatform(PlatformEntity platform) async {
    try {
      final result = await _platformRepository.createPlatform(platform);
      if (result.isFailure) {
        print('⚠️ Error adding platform: ${result.error}');
        throw Exception('Failed to add platform: ${result.error}');
      }
    } catch (e) {
      print('⚠️ Exception adding platform: $e');
      rethrow;
    }
  }
  
  /// Update an existing platform
  static Future<void> updatePlatform(PlatformEntity platform) async {
    try {
      final result = await _platformRepository.updatePlatform(platform);
      if (result.isFailure) {
        print('⚠️ Error updating platform: ${result.error}');
        throw Exception('Failed to update platform: ${result.error}');
      }
    } catch (e) {
      print('⚠️ Exception updating platform: $e');
      rethrow;
    }
  }
  
  /// Remove a platform
  static Future<void> removePlatform(String platformId) async {
    try {
      final result = await _platformRepository.deletePlatform(platformId);
      if (result.isFailure) {
        print('⚠️ Error removing platform: ${result.error}');
        throw Exception('Failed to remove platform: ${result.error}');
      }
    } catch (e) {
      print('⚠️ Exception removing platform: $e');
      rethrow;
    }
  }
  
  /// Get platform by ID
  static Future<PlatformEntity?> getPlatformById(String id) async {
    try {
      final result = await _platformRepository.getPlatformById(id);
      if (result.isSuccess) {
        return result.data;
      }
      
      print('⚠️ Error getting platform by ID: ${result.error}');
      return null;
    } catch (e) {
      print('⚠️ Exception getting platform by ID: $e');
      return null;
    }
  }
  
  /// Reset to default platforms
  static Future<void> resetToDefault() async {
    try {
      final result = await _platformRepository.resetToDefaultPlatforms();
      if (result.isFailure) {
        print('⚠️ Error resetting to default platforms: ${result.error}');
        throw Exception('Failed to reset platforms: ${result.error}');
      }
    } catch (e) {
      print('⚠️ Exception resetting platforms: $e');
      rethrow;
    }
  }
  
  /// Sync platforms between local and remote storage
  static Future<List<PlatformEntity>> syncPlatforms() async {
    try {
      final result = await _platformRepository.syncPlatforms();
      if (result.isSuccess) {
        return result.data!;
      }
      
      print('⚠️ Error syncing platforms: ${result.error}');
      return [];
    } catch (e) {
      print('⚠️ Exception syncing platforms: $e');
      return [];
    }
  }
  
  /// Initialize platforms for a new user (create default platforms)
  static Future<void> initializeForUser() async {
    try {
      final existingPlatforms = await getPlatforms();
      if (existingPlatforms.isEmpty) {
        // Create default platforms if user has none
        await resetToDefault();
      }
    } catch (e) {
      print('⚠️ Error initializing platforms for user: $e');
    }
  }
  
  /// Migrate existing SharedPreferences data to the new system
  static Future<void> migrateExistingData() async {
    try {
      final localDatasource = PlatformLocalDatasource();
      await localDatasource.migrateToHive();
    } catch (e) {
      print('⚠️ Error migrating existing platform data: $e');
    }
  }
}