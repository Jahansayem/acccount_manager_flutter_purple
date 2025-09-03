import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:account_manager/core/utils/result.dart';
import 'package:account_manager/domain/entities/customer_note_entity.dart';

/// Local data source for customer notes using Hive
class CustomerNoteLocalDataSource {
  /// Creates a customer note local data source
  const CustomerNoteLocalDataSource();

  /// Hive box name for customer notes
  static const String boxName = 'customer_notes';

  /// Get the Hive box for customer notes
  Box<CustomerNoteEntity> get _box => Hive.box<CustomerNoteEntity>(boxName);

  /// Create a new customer note locally
  Future<Result<CustomerNoteEntity>> createNote({
    required String customerId,
    required String noteText,
  }) async {
    print('💾 LOCAL_CREATE_NOTE: Creating note for customer: $customerId');
    
    try {
      final noteId = const Uuid().v4();
      final now = DateTime.now();
      
      final note = CustomerNoteEntity(
        id: noteId,
        customerId: customerId,
        noteText: noteText,
        createdAt: now,
        updatedAt: now,
      );

      await _box.put(noteId, note);
      
      print('✅ LOCAL_CREATE_NOTE: Note saved with ID: $noteId');
      return Result.success(note);
    } catch (e) {
      print('❌ LOCAL_CREATE_NOTE: Error creating note: $e');
      return Result.failure('Failed to create note locally: $e');
    }
  }

  /// Get all notes for a specific customer
  Future<Result<List<CustomerNoteEntity>>> getNotesByCustomerId(String customerId) async {
    print('💾 LOCAL_GET_NOTES: Getting notes for customer: $customerId');
    
    try {
      final allNotes = _box.values.toList();
      final customerNotes = allNotes
          .where((note) => note.customerId == customerId)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Sort by newest first

      print('✅ LOCAL_GET_NOTES: Found ${customerNotes.length} notes');
      return Result.success(customerNotes);
    } catch (e) {
      print('❌ LOCAL_GET_NOTES: Error getting notes: $e');
      return Result.failure('Failed to get notes locally: $e');
    }
  }

  /// Save a note to local storage (for sync purposes)
  Future<Result<void>> saveNote(CustomerNoteEntity note) async {
    print('💾 LOCAL_SAVE_NOTE: Saving note: ${note.id}');
    
    try {
      await _box.put(note.id, note);
      print('✅ LOCAL_SAVE_NOTE: Note saved');
      return Result.success(null);
    } catch (e) {
      print('❌ LOCAL_SAVE_NOTE: Error saving note: $e');
      return Result.failure('Failed to save note locally: $e');
    }
  }

  /// Update an existing note
  Future<Result<CustomerNoteEntity>> updateNote(CustomerNoteEntity note) async {
    print('💾 LOCAL_UPDATE_NOTE: Updating note: ${note.id}');
    
    try {
      final updatedNote = note.copyWith(
        updatedAt: DateTime.now(),
      );
      
      await _box.put(note.id, updatedNote);
      
      print('✅ LOCAL_UPDATE_NOTE: Note updated');
      return Result.success(updatedNote);
    } catch (e) {
      print('❌ LOCAL_UPDATE_NOTE: Error updating note: $e');
      return Result.failure('Failed to update note locally: $e');
    }
  }

  /// Delete a note
  Future<Result<void>> deleteNote(String noteId) async {
    print('💾 LOCAL_DELETE_NOTE: Deleting note: $noteId');
    
    try {
      await _box.delete(noteId);
      
      print('✅ LOCAL_DELETE_NOTE: Note deleted');
      return Result.success(null);
    } catch (e) {
      print('❌ LOCAL_DELETE_NOTE: Error deleting note: $e');
      return Result.failure('Failed to delete note locally: $e');
    }
  }

  /// Get a specific note by ID
  Future<Result<CustomerNoteEntity>> getNoteById(String noteId) async {
    print('💾 LOCAL_GET_NOTE: Getting note by ID: $noteId');
    
    try {
      final note = _box.get(noteId);
      
      if (note == null) {
        print('❌ LOCAL_GET_NOTE: Note not found');
        return Result.failure('Note not found');
      }
      
      print('✅ LOCAL_GET_NOTE: Note found');
      return Result.success(note);
    } catch (e) {
      print('❌ LOCAL_GET_NOTE: Error getting note: $e');
      return Result.failure('Failed to get note locally: $e');
    }
  }

  /// Get notes count for a customer
  Future<Result<int>> getNotesCount(String customerId) async {
    print('💾 LOCAL_COUNT_NOTES: Counting notes for customer: $customerId');
    
    try {
      final allNotes = _box.values.toList();
      final count = allNotes.where((note) => note.customerId == customerId).length;
      
      print('✅ LOCAL_COUNT_NOTES: Found $count notes');
      return Result.success(count);
    } catch (e) {
      print('❌ LOCAL_COUNT_NOTES: Error counting notes: $e');
      return Result.failure('Failed to count notes locally: $e');
    }
  }

  /// Clear all notes (for testing purposes)
  Future<Result<void>> clearAll() async {
    print('💾 LOCAL_CLEAR_ALL: Clearing all notes');
    
    try {
      await _box.clear();
      print('✅ LOCAL_CLEAR_ALL: All notes cleared');
      return Result.success(null);
    } catch (e) {
      print('❌ LOCAL_CLEAR_ALL: Error clearing notes: $e');
      return Result.failure('Failed to clear notes locally: $e');
    }
  }
}