import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:account_manager/core/utils/result.dart';
import 'package:account_manager/domain/entities/platform_entity.dart';
import 'package:account_manager/data/models/platform_model.dart';
import 'package:account_manager/core/utils/error_handler.dart';

/// Remote datasource for platform data using Supabase
class PlatformRemoteDatasource {
  final SupabaseClient _supabase;

  PlatformRemoteDatasource(this._supabase);

  /// Get all platforms for the current user
  Future<Result<List<PlatformEntity>>> getPlatforms() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        return Result.failure('User not authenticated');
      }

      final response = await _supabase
          .from('platforms')
          .select()
          .eq('user_id', user.id)
          .eq('is_active', true)
          .order('created_at', ascending: true);

      final platforms = (response as List)
          .map((json) => PlatformModel.fromJson(json).toEntity())
          .toList();

      return Result.success(platforms);
    } catch (e) {
      print('⚠️ Error getting platforms from remote: $e');
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  /// Get platform by ID
  Future<Result<PlatformEntity?>> getPlatformById(String id) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        return Result.failure('User not authenticated');
      }

      final response = await _supabase
          .from('platforms')
          .select()
          .eq('id', id)
          .eq('user_id', user.id)
          .single();

      if (response != null) {
        final platform = PlatformModel.fromJson(response).toEntity();
        return Result.success(platform);
      }

      return Result.success(null);
    } catch (e) {
      print('⚠️ Error getting platform by ID from remote: $e');
      return Result.success(null); // Return null instead of error for not found
    }
  }

  /// Create a new platform
  Future<Result<PlatformEntity>> createPlatform(PlatformEntity platform) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        return Result.failure('User not authenticated');
      }

      final model = PlatformModel.fromEntity(platform, user.id);

      final response = await _supabase
          .from('platforms')
          .insert(model.toJson())
          .select()
          .single();

      final createdPlatform = PlatformModel.fromJson(response).toEntity();
      return Result.success(createdPlatform);
    } catch (e) {
      print('⚠️ Error creating platform in remote: $e');
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  /// Update a platform
  Future<Result<PlatformEntity>> updatePlatform(PlatformEntity platform) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        return Result.failure('User not authenticated');
      }

      final model = PlatformModel.fromEntity(platform, user.id);

      final response = await _supabase
          .from('platforms')
          .update({
            'name': model.name,
            'description': model.description,
            'icon_type': model.iconType,
            'icon_data': model.iconData,
            'color_hex': model.colorHex,
            'is_active': model.isActive,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', platform.id)
          .eq('user_id', user.id)
          .select()
          .single();

      final updatedPlatform = PlatformModel.fromJson(response).toEntity();
      return Result.success(updatedPlatform);
    } catch (e) {
      print('⚠️ Error updating platform in remote: $e');
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  /// Delete a platform (soft delete by setting is_active to false)
  Future<Result<void>> deletePlatform(String id) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        return Result.failure('User not authenticated');
      }

      await _supabase
          .from('platforms')
          .update({
            'is_active': false,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .eq('user_id', user.id);

      return Result.success(null);
    } catch (e) {
      print('⚠️ Error deleting platform from remote: $e');
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  /// Hard delete a platform (permanent removal)
  Future<Result<void>> hardDeletePlatform(String id) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        return Result.failure('User not authenticated');
      }

      await _supabase
          .from('platforms')
          .delete()
          .eq('id', id)
          .eq('user_id', user.id);

      return Result.success(null);
    } catch (e) {
      print('⚠️ Error hard deleting platform from remote: $e');
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  /// Clear all platforms for the current user
  Future<Result<void>> clearAllPlatforms() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        return Result.failure('User not authenticated');
      }

      await _supabase.from('platforms').delete().eq('user_id', user.id);

      return Result.success(null);
    } catch (e) {
      print('⚠️ Error clearing all platforms from remote: $e');
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  /// Batch create platforms (for initial setup or reset)
  Future<Result<List<PlatformEntity>>> batchCreatePlatforms(
    List<PlatformEntity> platforms,
  ) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        return Result.failure('User not authenticated');
      }

      final models = platforms
          .map((platform) => PlatformModel.fromEntity(platform, user.id))
          .toList();

      final jsonList = models.map((model) => model.toJson()).toList();

      final response =
          await _supabase.from('platforms').insert(jsonList).select();

      final createdPlatforms = (response as List)
          .map((json) => PlatformModel.fromJson(json).toEntity())
          .toList();

      return Result.success(createdPlatforms);
    } catch (e) {
      print('⚠️ Error batch creating platforms in remote: $e');
      return Result.failure(ErrorHandler.getErrorMessage(e));
    }
  }

  /// Check if user has any platforms
  Future<Result<bool>> hasPlatforms() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        return Result.success(false);
      }

      final response = await _supabase
          .from('platforms')
          .select('id')
          .eq('user_id', user.id)
          .eq('is_active', true)
          .limit(1);

      return Result.success((response as List).isNotEmpty);
    } catch (e) {
      print('⚠️ Error checking if user has platforms: $e');
      return Result.success(false);
    }
  }
}
