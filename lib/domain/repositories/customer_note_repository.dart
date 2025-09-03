import 'package:account_manager/core/utils/result.dart';
import 'package:account_manager/domain/entities/customer_note_entity.dart';

/// Repository interface for customer notes operations
abstract class CustomerNoteRepository {
  /// Create a new customer note
  Future<Result<CustomerNoteEntity>> createNote({
    required String customerId,
    required String noteText,
  });

  /// Get all notes for a specific customer
  Future<Result<List<CustomerNoteEntity>>> getNotesByCustomerId(String customerId);

  /// Update an existing note
  Future<Result<CustomerNoteEntity>> updateNote(CustomerNoteEntity note);

  /// Delete a note
  Future<Result<void>> deleteNote(String noteId);

  /// Get a specific note by ID
  Future<Result<CustomerNoteEntity>> getNoteById(String noteId);

  /// Get notes count for a customer
  Future<Result<int>> getNotesCount(String customerId);
}