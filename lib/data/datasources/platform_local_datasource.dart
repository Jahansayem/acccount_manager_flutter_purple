import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:account_manager/domain/entities/platform_entity.dart';
import 'package:account_manager/core/constants/enums.dart';

/// Local datasource for platform data using Hive and SharedPreferences
class PlatformLocalDatasource {
  static const String _platformsBox = 'platforms';
  static const String _platformsKey = 'platform_options';
  static const String _pendingSyncKey = 'platforms_pending_sync';

  /// Get all platforms from local storage
  Future<List<PlatformEntity>> getPlatforms() async {
    try {
      // Try Hive first (preferred local storage)
      if (Hive.isBoxOpen(_platformsBox)) {
        final box = Hive.box<PlatformEntity>(_platformsBox);
        return box.values.toList();
      }
      
      // Fallback to SharedPreferences for backward compatibility
      final prefs = await SharedPreferences.getInstance();
      final platformsJson = prefs.getStringList(_platformsKey);
      
      if (platformsJson == null || platformsJson.isEmpty) {
        return [];
      }
      
      return platformsJson.map((jsonStr) {
        final json = jsonDecode(jsonStr) as Map<String, dynamic>;
        return PlatformEntity.fromJson(json);
      }).toList();
    } catch (e) {
      print('⚠️ Error getting platforms from local storage: $e');
      return [];
    }
  }

  /// Get platform by ID from local storage
  Future<PlatformEntity?> getPlatformById(String id) async {
    try {
      final platforms = await getPlatforms();
      return platforms.cast<PlatformEntity?>().firstWhere(
        (platform) => platform!.id == id,
        orElse: () => null,
      );
    } catch (e) {
      print('⚠️ Error getting platform by ID from local storage: $e');
      return null;
    }
  }

  /// Create a new platform in local storage
  Future<void> createPlatform(PlatformEntity platform) async {
    try {
      // Use Hive if available
      if (Hive.isBoxOpen(_platformsBox)) {
        final box = Hive.box<PlatformEntity>(_platformsBox);
        await box.put(platform.id, platform);
        return;
      }
      
      // Fallback to SharedPreferences
      final platforms = await getPlatforms();
      platforms.add(platform);
      await _savePlatformsToPrefs(platforms);
    } catch (e) {
      print('⚠️ Error creating platform in local storage: $e');
      rethrow;
    }
  }

  /// Update a platform in local storage
  Future<void> updatePlatform(PlatformEntity platform) async {
    try {
      // Use Hive if available
      if (Hive.isBoxOpen(_platformsBox)) {
        final box = Hive.box<PlatformEntity>(_platformsBox);
        await box.put(platform.id, platform);
        return;
      }
      
      // Fallback to SharedPreferences
      final platforms = await getPlatforms();
      final index = platforms.indexWhere((p) => p.id == platform.id);
      
      if (index != -1) {
        platforms[index] = platform;
        await _savePlatformsToPrefs(platforms);
      }
    } catch (e) {
      print('⚠️ Error updating platform in local storage: $e');
      rethrow;
    }
  }

  /// Delete a platform from local storage
  Future<void> deletePlatform(String id) async {
    try {
      // Use Hive if available
      if (Hive.isBoxOpen(_platformsBox)) {
        final box = Hive.box<PlatformEntity>(_platformsBox);
        await box.delete(id);
        return;
      }
      
      // Fallback to SharedPreferences
      final platforms = await getPlatforms();
      platforms.removeWhere((platform) => platform.id == id);
      await _savePlatformsToPrefs(platforms);
    } catch (e) {
      print('⚠️ Error deleting platform from local storage: $e');
      rethrow;
    }
  }

  /// Cache platforms from remote to local storage
  Future<void> cachePlatforms(List<PlatformEntity> platforms) async {
    try {
      // Use Hive if available
      if (Hive.isBoxOpen(_platformsBox)) {
        final box = Hive.box<PlatformEntity>(_platformsBox);
        await box.clear();
        for (final platform in platforms) {
          await box.put(platform.id, platform);
        }
        return;
      }
      
      // Fallback to SharedPreferences
      await _savePlatformsToPrefs(platforms);
    } catch (e) {
      print('⚠️ Error caching platforms to local storage: $e');
      rethrow;
    }
  }

  /// Clear all platforms from local storage
  Future<void> clearAllPlatforms() async {
    try {
      // Use Hive if available
      if (Hive.isBoxOpen(_platformsBox)) {
        final box = Hive.box<PlatformEntity>(_platformsBox);
        await box.clear();
      }
      
      // Also clear SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_platformsKey);
    } catch (e) {
      print('⚠️ Error clearing platforms from local storage: $e');
      rethrow;
    }
  }

  /// Mark platform as pending sync (for offline support)
  Future<void> markAsPendingSync(String platformId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final pendingIds = prefs.getStringList(_pendingSyncKey) ?? [];
      
      if (!pendingIds.contains(platformId)) {
        pendingIds.add(platformId);
        await prefs.setStringList(_pendingSyncKey, pendingIds);
      }
    } catch (e) {
      print('⚠️ Error marking platform as pending sync: $e');
    }
  }

  /// Get platforms that are pending sync
  Future<List<String>> getPendingSyncIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_pendingSyncKey) ?? [];
    } catch (e) {
      print('⚠️ Error getting pending sync IDs: $e');
      return [];
    }
  }

  /// Clear platform from pending sync
  Future<void> clearFromPendingSync(String platformId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final pendingIds = prefs.getStringList(_pendingSyncKey) ?? [];
      pendingIds.remove(platformId);
      await prefs.setStringList(_pendingSyncKey, pendingIds);
    } catch (e) {
      print('⚠️ Error clearing platform from pending sync: $e');
    }
  }

  /// Migrate data from SharedPreferences to Hive (for backward compatibility)
  Future<void> migrateToHive() async {
    try {
      if (!Hive.isBoxOpen(_platformsBox)) {
        return; // Can't migrate if Hive box is not open
      }
      
      final box = Hive.box<PlatformEntity>(_platformsBox);
      
      // Check if Hive already has data
      if (box.isNotEmpty) {
        return; // Already migrated
      }
      
      // Get data from SharedPreferences
      final platforms = await getPlatforms();
      
      if (platforms.isNotEmpty) {
        // Migrate to Hive
        for (final platform in platforms) {
          await box.put(platform.id, platform);
        }
        
        // Clear SharedPreferences after successful migration
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_platformsKey);
        
        print('✅ Successfully migrated ${platforms.length} platforms to Hive');
      }
    } catch (e) {
      print('⚠️ Error migrating platforms to Hive: $e');
    }
  }

  /// Helper method to save platforms to SharedPreferences
  Future<void> _savePlatformsToPrefs(List<PlatformEntity> platforms) async {
    final prefs = await SharedPreferences.getInstance();
    final platformsJson = platforms.map((platform) => 
        jsonEncode(platform.toJson())).toList();
    await prefs.setStringList(_platformsKey, platformsJson);
  }
}