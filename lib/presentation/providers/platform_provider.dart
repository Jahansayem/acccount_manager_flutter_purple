import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:account_manager/domain/entities/platform_entity.dart';
import 'package:account_manager/domain/repositories/platform_repository.dart';
import 'package:account_manager/data/repositories/platform_repository_impl.dart';
import 'package:account_manager/data/datasources/platform_local_datasource.dart';
import 'package:account_manager/data/datasources/platform_remote_datasource.dart';
import 'package:account_manager/core/services/supabase_service.dart';
import 'package:account_manager/core/utils/result.dart';
import 'package:account_manager/core/constants/enums.dart';

part 'platform_provider.g.dart';

/// Provider for platform local datasource
@riverpod
PlatformLocalDatasource platformLocalDatasource(
    PlatformLocalDatasourceRef ref) {
  return PlatformLocalDatasource();
}

/// Provider for platform remote datasource
@riverpod
PlatformRemoteDatasource platformRemoteDatasource(
    PlatformRemoteDatasourceRef ref) {
  return PlatformRemoteDatasource(SupabaseService.client);
}

/// Provider for platform repository
@riverpod
PlatformRepository platformRepository(PlatformRepositoryRef ref) {
  final localDatasource = ref.watch(platformLocalDatasourceProvider);
  final remoteDatasource = ref.watch(platformRemoteDatasourceProvider);
  return PlatformRepositoryImpl(localDatasource, remoteDatasource);
}

/// Provider for platform list with loading state
@riverpod
class PlatformNotifier extends _$PlatformNotifier {
  @override
  Future<List<PlatformEntity>> build() async {
    final repository = ref.read(platformRepositoryProvider);
    final result = await repository.getPlatforms();

    if (result.isSuccess) {
      return result.data!;
    }

    // Return empty list on error, but log the error
    print('❌ Error loading platforms: ${result.error}');
    return [];
  }

  /// Refresh platforms from remote
  Future<void> refresh() async {
    state = const AsyncLoading();
    final repository = ref.read(platformRepositoryProvider);
    final result = await repository.syncPlatforms();

    if (result.isSuccess) {
      state = AsyncData(result.data!);
    } else {
      state = AsyncError(result.error ?? 'Unknown error', StackTrace.current);
    }
  }

  /// Add a new platform
  Future<bool> addPlatform({
    required String name,
    String? description,
    String? iconValue,
    String? colorHex,
  }) async {
    try {
      final repository = ref.read(platformRepositoryProvider);

      final newPlatform = PlatformEntity(
        id: '', // Will be generated in repository
        name: name,
        description: description,
        iconType: IconType.emoji,
        iconValue: iconValue ?? '📱',
        colorHex: colorHex ?? '#6A5ACD',
        isActive: true,
        createdAt: DateTime.now(),
      );

      final result = await repository.createPlatform(newPlatform);

      if (result.isSuccess) {
        // Refresh the platform list
        await refresh();
        return true;
      } else {
        print('❌ Error adding platform: ${result.error}');
        return false;
      }
    } catch (e) {
      print('❌ Exception adding platform: $e');
      return false;
    }
  }

  /// Update an existing platform
  Future<bool> updatePlatform(PlatformEntity platform) async {
    try {
      final repository = ref.read(platformRepositoryProvider);
      final result = await repository.updatePlatform(platform);

      if (result.isSuccess) {
        // Refresh the platform list
        await refresh();
        return true;
      } else {
        print('❌ Error updating platform: ${result.error}');
        return false;
      }
    } catch (e) {
      print('❌ Exception updating platform: $e');
      return false;
    }
  }

  /// Delete a platform
  Future<bool> deletePlatform(String id) async {
    try {
      final repository = ref.read(platformRepositoryProvider);
      final result = await repository.deletePlatform(id);

      if (result.isSuccess) {
        // Refresh the platform list with timeout protection
        try {
          await Future.any([
            refresh(),
            Future<void>.delayed(const Duration(seconds: 10)),
          ]);
        } catch (refreshError) {
          print('⚠️ Warning: Failed to refresh platform list after deletion: $refreshError');
          // Don't fail the entire operation if refresh fails
        }
        return true;
      } else {
        print('❌ Error deleting platform: ${result.error}');
        return false;
      }
    } catch (e) {
      print('❌ Exception deleting platform: $e');
      return false;
    }
  }

  /// Reset to default platforms
  Future<bool> resetToDefault() async {
    try {
      final repository = ref.read(platformRepositoryProvider);
      final result = await repository.resetToDefaultPlatforms();

      if (result.isSuccess) {
        state = AsyncData(result.data!);
        return true;
      } else {
        print('❌ Error resetting to default platforms: ${result.error}');
        return false;
      }
    } catch (e) {
      print('❌ Exception resetting platforms: $e');
      return false;
    }
  }

  /// Get platform by ID
  Future<PlatformEntity?> getPlatformById(String id) async {
    final repository = ref.read(platformRepositoryProvider);
    final result = await repository.getPlatformById(id);

    if (result.isSuccess) {
      return result.data;
    }

    return null;
  }
}

/// Provider for checking if platforms are loading
@riverpod
bool platformsLoading(PlatformsLoadingRef ref) {
  final platformsAsync = ref.watch(platformNotifierProvider);
  return platformsAsync.isLoading;
}

/// Provider for checking if there are any platforms
@riverpod
bool hasPlatforms(HasPlatformsRef ref) {
  final platformsAsync = ref.watch(platformNotifierProvider);
  return platformsAsync.whenData((platforms) => platforms.isNotEmpty).value ??
      false;
}

/// Provider for getting platforms as a stream (for real-time updates)
@riverpod
Stream<List<PlatformEntity>> platformStream(PlatformStreamRef ref) async* {
  // Initial load
  yield* Stream.fromFuture(ref.read(platformNotifierProvider.future));

  // Watch for changes and yield updated data
  ref.listen(platformNotifierProvider, (previous, next) {
    // This will cause the stream to emit new data when platforms change
  });
}
