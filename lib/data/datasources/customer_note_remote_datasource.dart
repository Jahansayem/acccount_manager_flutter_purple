import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:account_manager/core/services/supabase_service.dart';
import 'package:account_manager/presentation/providers/supabase_provider.dart';
import 'package:account_manager/core/utils/result.dart';
import 'package:account_manager/data/models/customer_note_model.dart';
import 'package:account_manager/domain/entities/customer_note_entity.dart';

/// Remote data source for customer notes using Supabase
class CustomerNoteRemoteDataSource {
  /// Creates a customer note remote data source
  const CustomerNoteRemoteDataSource({
    required this.supabaseService,
  });

  /// Supabase service for database operations
  final SupabaseServiceWrapper supabaseService;

  /// Table name for customer notes
  static const String tableName = 'customer_notes';

  /// Get current user ID
  String? get _currentUserId => supabaseService.currentUser?.id;

  /// Create a new customer note remotely
  Future<Result<CustomerNoteEntity>> createNote({
    required String customerId,
    required String noteText,
  }) async {
    print('🌐 REMOTE_CREATE_NOTE: Starting remote createNote for customer: $customerId');
    
    try {
      if (_currentUserId == null) {
        print('❌ REMOTE_CREATE_NOTE: No authenticated user');
        return Result.failure('User not authenticated');
      }

      final noteId = const Uuid().v4();
      final now = DateTime.now();
      
      final noteData = {
        'id': noteId,
        'customer_id': customerId,
        'note_text': noteText,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
        'user_id': _currentUserId, // Required for RLS policy
      };

      print('🌐 REMOTE_CREATE_NOTE: Inserting note data: $noteData');

      final response = await supabaseService.client
          .from(tableName)
          .insert(noteData)
          .select()
          .single();

      print('✅ REMOTE_CREATE_NOTE: Note created successfully: $response');

      final model = CustomerNoteModel.fromJson(response);
      return Result.success(model.toEntity());
    } on PostgrestException catch (e) {
      print('❌ REMOTE_CREATE_NOTE: Database error: ${e.message} (${e.code})');
      return Result.failure('Database error: ${e.message}');
    } catch (e) {
      print('❌ REMOTE_CREATE_NOTE: Unexpected error: $e');
      return Result.failure('Failed to create note: $e');
    }
  }

  /// Get all notes for a specific customer
  Future<Result<List<CustomerNoteEntity>>> getNotesByCustomerId(String customerId) async {
    print('🌐 REMOTE_GET_NOTES: Getting notes for customer: $customerId');
    
    try {
      if (_currentUserId == null) {
        print('❌ REMOTE_GET_NOTES: No authenticated user');
        return Result.failure('User not authenticated');
      }

      final response = await supabaseService.client
          .from(tableName)
          .select()
          .eq('customer_id', customerId)
          .eq('user_id', _currentUserId!) // RLS policy enforcement
          .order('created_at', ascending: false);

      print('✅ REMOTE_GET_NOTES: Retrieved ${response.length} notes');

      final notes = (response as List<dynamic>)
          .map((json) => CustomerNoteModel.fromJson(json).toEntity())
          .toList();

      return Result.success(notes);
    } on PostgrestException catch (e) {
      print('❌ REMOTE_GET_NOTES: Database error: ${e.message} (${e.code})');
      return Result.failure('Database error: ${e.message}');
    } catch (e) {
      print('❌ REMOTE_GET_NOTES: Unexpected error: $e');
      return Result.failure('Failed to get notes: $e');
    }
  }

  /// Update an existing note
  Future<Result<CustomerNoteEntity>> updateNote(CustomerNoteEntity note) async {
    print('🌐 REMOTE_UPDATE_NOTE: Updating note: ${note.id}');
    
    try {
      if (_currentUserId == null) {
        print('❌ REMOTE_UPDATE_NOTE: No authenticated user');
        return Result.failure('User not authenticated');
      }

      final updatedNote = note.copyWith(updatedAt: DateTime.now());
      final model = CustomerNoteModel.fromEntity(updatedNote);
      final noteData = model.toJson();

      print('🌐 REMOTE_UPDATE_NOTE: Updating with data: $noteData');

      final response = await supabaseService.client
          .from(tableName)
          .update(noteData)
          .eq('id', note.id)
          .eq('user_id', _currentUserId!) // RLS policy enforcement
          .select()
          .single();

      print('✅ REMOTE_UPDATE_NOTE: Note updated successfully: $response');

      final updatedModel = CustomerNoteModel.fromJson(response);
      return Result.success(updatedModel.toEntity());
    } on PostgrestException catch (e) {
      print('❌ REMOTE_UPDATE_NOTE: Database error: ${e.message} (${e.code})');
      return Result.failure('Database error: ${e.message}');
    } catch (e) {
      print('❌ REMOTE_UPDATE_NOTE: Unexpected error: $e');
      return Result.failure('Failed to update note: $e');
    }
  }

  /// Delete a note
  Future<Result<void>> deleteNote(String noteId) async {
    print('🌐 REMOTE_DELETE_NOTE: Deleting note: $noteId');
    
    try {
      if (_currentUserId == null) {
        print('❌ REMOTE_DELETE_NOTE: No authenticated user');
        return Result.failure('User not authenticated');
      }

      await supabaseService.client
          .from(tableName)
          .delete()
          .eq('id', noteId)
          .eq('user_id', _currentUserId!); // RLS policy enforcement

      print('✅ REMOTE_DELETE_NOTE: Note deleted successfully');
      return Result.success(null);
    } on PostgrestException catch (e) {
      print('❌ REMOTE_DELETE_NOTE: Database error: ${e.message} (${e.code})');
      return Result.failure('Database error: ${e.message}');
    } catch (e) {
      print('❌ REMOTE_DELETE_NOTE: Unexpected error: $e');
      return Result.failure('Failed to delete note: $e');
    }
  }

  /// Get a specific note by ID
  Future<Result<CustomerNoteEntity>> getNoteById(String noteId) async {
    print('🌐 REMOTE_GET_NOTE: Getting note by ID: $noteId');
    
    try {
      if (_currentUserId == null) {
        print('❌ REMOTE_GET_NOTE: No authenticated user');
        return Result.failure('User not authenticated');
      }

      final response = await supabaseService.client
          .from(tableName)
          .select()
          .eq('id', noteId)
          .eq('user_id', _currentUserId!) // RLS policy enforcement
          .single();

      print('✅ REMOTE_GET_NOTE: Note retrieved successfully: $response');

      final model = CustomerNoteModel.fromJson(response);
      return Result.success(model.toEntity());
    } on PostgrestException catch (e) {
      print('❌ REMOTE_GET_NOTE: Database error: ${e.message} (${e.code})');
      return Result.failure('Database error: ${e.message}');
    } catch (e) {
      print('❌ REMOTE_GET_NOTE: Unexpected error: $e');
      return Result.failure('Failed to get note: $e');
    }
  }

  /// Get notes count for a customer
  Future<Result<int>> getNotesCount(String customerId) async {
    print('🌐 REMOTE_COUNT_NOTES: Counting notes for customer: $customerId');
    
    try {
      if (_currentUserId == null) {
        print('❌ REMOTE_COUNT_NOTES: No authenticated user');
        return Result.failure('User not authenticated');
      }

      final response = await supabaseService.client
          .from(tableName)
          .select('id')
          .eq('customer_id', customerId)
          .eq('user_id', _currentUserId!); // RLS policy enforcement

      final count = response.length;
      print('✅ REMOTE_COUNT_NOTES: Found $count notes');
      return Result.success(count);
    } on PostgrestException catch (e) {
      print('❌ REMOTE_COUNT_NOTES: Database error: ${e.message} (${e.code})');
      return Result.failure('Database error: ${e.message}');
    } catch (e) {
      print('❌ REMOTE_COUNT_NOTES: Unexpected error: $e');
      return Result.failure('Failed to count notes: $e');
    }
  }
}