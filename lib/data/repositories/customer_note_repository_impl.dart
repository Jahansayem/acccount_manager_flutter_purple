import 'package:account_manager/core/utils/result.dart';
import 'package:account_manager/data/datasources/customer_note_local_datasource.dart';
import 'package:account_manager/data/datasources/customer_note_remote_datasource.dart';
import 'package:account_manager/domain/entities/customer_note_entity.dart';
import 'package:account_manager/domain/repositories/customer_note_repository.dart';

/// Implementation of customer note repository
class CustomerNoteRepositoryImpl implements CustomerNoteRepository {
  /// Creates a customer note repository implementation
  const CustomerNoteRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  /// Local data source for offline storage
  final CustomerNoteLocalDataSource localDataSource;

  /// Remote data source for cloud sync
  final CustomerNoteRemoteDataSource remoteDataSource;

  @override
  Future<Result<CustomerNoteEntity>> createNote({
    required String customerId,
    required String noteText,
  }) async {
    print('🏪 REPO_CREATE_NOTE: Starting createNote for customer: $customerId');
    
    try {
      // Create note locally first
      final localResult = await localDataSource.createNote(
        customerId: customerId,
        noteText: noteText,
      );

      if (localResult.isFailure) {
        print('❌ REPO_CREATE_NOTE: Local creation failed: ${localResult.error}');
        return localResult;
      }

      print('✅ REPO_CREATE_NOTE: Local creation successful');

      // Try to sync to remote
      try {
        final remoteResult = await remoteDataSource.createNote(
          customerId: customerId,
          noteText: noteText,
        );

        if (remoteResult.isFailure) {
          print('⚠️ REPO_CREATE_NOTE: Remote sync failed, but local succeeded');
        } else {
          print('✅ REPO_CREATE_NOTE: Remote sync successful');
        }
      } catch (e) {
        print('⚠️ REPO_CREATE_NOTE: Remote sync error (offline?): $e');
      }

      return localResult;
    } catch (e) {
      print('❌ REPO_CREATE_NOTE: Repository error: $e');
      return Result.failure('Failed to create note: $e');
    }
  }

  @override
  Future<Result<List<CustomerNoteEntity>>> getNotesByCustomerId(String customerId) async {
    print('🏪 REPO_GET_NOTES: Getting notes for customer: $customerId');
    
    try {
      // Try to sync from remote first
      List<CustomerNoteEntity>? remoteNotes;
      try {
        final remoteResult = await remoteDataSource.getNotesByCustomerId(customerId);
        if (remoteResult.isSuccess) {
          print('✅ REPO_GET_NOTES: Remote fetch successful, got ${remoteResult.data!.length} notes');
          remoteNotes = remoteResult.data!;
          
          // Clear existing local notes for this customer first to avoid duplicates
          final localResult = await localDataSource.getNotesByCustomerId(customerId);
          if (localResult.isSuccess) {
            for (final existingNote in localResult.data!) {
              await localDataSource.deleteNote(existingNote.id);
            }
          }
          
          // Now save remote notes to local
          for (final note in remoteNotes) {
            await localDataSource.saveNote(note);
          }
          print('✅ REPO_GET_NOTES: Synced ${remoteNotes.length} remote notes to local');
        }
      } catch (e) {
        print('⚠️ REPO_GET_NOTES: Remote fetch error (offline?): $e');
      }

      // If we have fresh remote data, return it directly to avoid any sync issues
      if (remoteNotes != null) {
        print('📋 REPO_GET_NOTES: Returning ${remoteNotes.length} notes from remote');
        return Result.success(remoteNotes);
      }

      // Otherwise return from local storage
      final localResult = await localDataSource.getNotesByCustomerId(customerId);
      print('📋 REPO_GET_NOTES: Returning ${localResult.data?.length ?? 0} notes from local');
      return localResult;
    } catch (e) {
      print('❌ REPO_GET_NOTES: Repository error: $e');
      return Result.failure('Failed to get notes: $e');
    }
  }

  @override
  Future<Result<CustomerNoteEntity>> updateNote(CustomerNoteEntity note) async {
    print('🏪 REPO_UPDATE_NOTE: Updating note: ${note.id}');
    
    try {
      // Update locally first
      final localResult = await localDataSource.updateNote(note);

      if (localResult.isFailure) {
        print('❌ REPO_UPDATE_NOTE: Local update failed: ${localResult.error}');
        return localResult;
      }

      print('✅ REPO_UPDATE_NOTE: Local update successful');

      // Try to sync to remote
      try {
        final remoteResult = await remoteDataSource.updateNote(note);

        if (remoteResult.isFailure) {
          print('⚠️ REPO_UPDATE_NOTE: Remote sync failed, but local succeeded');
        } else {
          print('✅ REPO_UPDATE_NOTE: Remote sync successful');
        }
      } catch (e) {
        print('⚠️ REPO_UPDATE_NOTE: Remote sync error (offline?): $e');
      }

      return localResult;
    } catch (e) {
      print('❌ REPO_UPDATE_NOTE: Repository error: $e');
      return Result.failure('Failed to update note: $e');
    }
  }

  @override
  Future<Result<void>> deleteNote(String noteId) async {
    print('🏪 REPO_DELETE_NOTE: Deleting note: $noteId');
    
    try {
      // Delete locally first
      final localResult = await localDataSource.deleteNote(noteId);

      if (localResult.isFailure) {
        print('❌ REPO_DELETE_NOTE: Local deletion failed: ${localResult.error}');
        return localResult;
      }

      print('✅ REPO_DELETE_NOTE: Local deletion successful');

      // Try to sync to remote
      try {
        final remoteResult = await remoteDataSource.deleteNote(noteId);

        if (remoteResult.isFailure) {
          print('⚠️ REPO_DELETE_NOTE: Remote sync failed, but local succeeded');
        } else {
          print('✅ REPO_DELETE_NOTE: Remote sync successful');
        }
      } catch (e) {
        print('⚠️ REPO_DELETE_NOTE: Remote sync error (offline?): $e');
      }

      return localResult;
    } catch (e) {
      print('❌ REPO_DELETE_NOTE: Repository error: $e');
      return Result.failure('Failed to delete note: $e');
    }
  }

  @override
  Future<Result<CustomerNoteEntity>> getNoteById(String noteId) async {
    print('🏪 REPO_GET_NOTE: Getting note by ID: $noteId');
    
    try {
      final result = await localDataSource.getNoteById(noteId);
      print('📋 REPO_GET_NOTE: ${result.isSuccess ? 'Found' : 'Not found'} note');
      return result;
    } catch (e) {
      print('❌ REPO_GET_NOTE: Repository error: $e');
      return Result.failure('Failed to get note: $e');
    }
  }

  @override
  Future<Result<int>> getNotesCount(String customerId) async {
    print('🏪 REPO_COUNT_NOTES: Getting notes count for customer: $customerId');
    
    try {
      final result = await localDataSource.getNotesCount(customerId);
      print('📊 REPO_COUNT_NOTES: Count: ${result.data ?? 0}');
      return result;
    } catch (e) {
      print('❌ REPO_COUNT_NOTES: Repository error: $e');
      return Result.failure('Failed to get notes count: $e');
    }
  }
}