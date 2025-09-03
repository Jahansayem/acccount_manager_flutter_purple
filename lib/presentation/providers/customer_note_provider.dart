import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:account_manager/core/utils/result.dart';
import 'package:account_manager/data/datasources/customer_note_local_datasource.dart';
import 'package:account_manager/data/datasources/customer_note_remote_datasource.dart';
import 'package:account_manager/data/repositories/customer_note_repository_impl.dart';
import 'package:account_manager/domain/entities/customer_note_entity.dart';
import 'package:account_manager/domain/repositories/customer_note_repository.dart';
import 'package:account_manager/presentation/providers/supabase_provider.dart';

part 'customer_note_provider.g.dart';

/// Provider for customer note local data source
@riverpod
CustomerNoteLocalDataSource customerNoteLocalDataSource(CustomerNoteLocalDataSourceRef ref) {
  return const CustomerNoteLocalDataSource();
}

/// Provider for customer note remote data source
@riverpod
CustomerNoteRemoteDataSource customerNoteRemoteDataSource(CustomerNoteRemoteDataSourceRef ref) {
  final supabaseService = ref.watch(supabaseServiceProvider);
  return CustomerNoteRemoteDataSource(supabaseService: supabaseService);
}

/// Provider for customer note repository
@riverpod
CustomerNoteRepository customerNoteRepository(CustomerNoteRepositoryRef ref) {
  final localDataSource = ref.watch(customerNoteLocalDataSourceProvider);
  final remoteDataSource = ref.watch(customerNoteRemoteDataSourceProvider);
  return CustomerNoteRepositoryImpl(
    localDataSource: localDataSource,
    remoteDataSource: remoteDataSource,
  );
}

/// Provider for customer notes by customer ID
@riverpod
class CustomerNotesNotifier extends _$CustomerNotesNotifier {
  @override
  FutureOr<List<CustomerNoteEntity>> build(String customerId) async {
    print('📝 CUSTOMER_NOTES_NOTIFIER: Building for customer: $customerId');
    
    final repository = ref.read(customerNoteRepositoryProvider);
    final result = await repository.getNotesByCustomerId(customerId);
    
    if (result.isFailure) {
      print('❌ CUSTOMER_NOTES_NOTIFIER: Failed to load notes: ${result.error}');
      throw Exception(result.error);
    }
    
    print('✅ CUSTOMER_NOTES_NOTIFIER: Loaded ${result.data!.length} notes');
    return result.data!;
  }

  /// Create a new note
  Future<void> createNote({
    required String customerId,
    required String noteText,
  }) async {
    print('📝 CUSTOMER_NOTES_NOTIFIER: Creating note for customer: $customerId');
    
    if (noteText.trim().isEmpty) {
      print('❌ CUSTOMER_NOTES_NOTIFIER: Note text is empty');
      throw Exception('Note text cannot be empty');
    }

    state = const AsyncValue.loading();

    try {
      final repository = ref.read(customerNoteRepositoryProvider);
      final result = await repository.createNote(
        customerId: customerId,
        noteText: noteText.trim(),
      );

      if (result.isFailure) {
        print('❌ CUSTOMER_NOTES_NOTIFIER: Failed to create note: ${result.error}');
        state = AsyncValue.error(result.error!, StackTrace.current);
        return;
      }

      print('✅ CUSTOMER_NOTES_NOTIFIER: Note created successfully');
      
      // Refresh the notes list
      await _refreshNotes(customerId);
    } catch (e, stackTrace) {
      print('❌ CUSTOMER_NOTES_NOTIFIER: Unexpected error creating note: $e');
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// Update an existing note
  Future<void> updateNote(CustomerNoteEntity note) async {
    print('📝 CUSTOMER_NOTES_NOTIFIER: Updating note: ${note.id}');
    
    if (note.noteText.trim().isEmpty) {
      print('❌ CUSTOMER_NOTES_NOTIFIER: Note text is empty');
      throw Exception('Note text cannot be empty');
    }

    state = const AsyncValue.loading();

    try {
      final repository = ref.read(customerNoteRepositoryProvider);
      final result = await repository.updateNote(note);

      if (result.isFailure) {
        print('❌ CUSTOMER_NOTES_NOTIFIER: Failed to update note: ${result.error}');
        state = AsyncValue.error(result.error!, StackTrace.current);
        return;
      }

      print('✅ CUSTOMER_NOTES_NOTIFIER: Note updated successfully');
      
      // Refresh the notes list
      await _refreshNotes(note.customerId);
    } catch (e, stackTrace) {
      print('❌ CUSTOMER_NOTES_NOTIFIER: Unexpected error updating note: $e');
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// Delete a note
  Future<void> deleteNote(CustomerNoteEntity note) async {
    print('📝 CUSTOMER_NOTES_NOTIFIER: Deleting note: ${note.id}');
    
    state = const AsyncValue.loading();

    try {
      final repository = ref.read(customerNoteRepositoryProvider);
      final result = await repository.deleteNote(note.id);

      if (result.isFailure) {
        print('❌ CUSTOMER_NOTES_NOTIFIER: Failed to delete note: ${result.error}');
        state = AsyncValue.error(result.error!, StackTrace.current);
        return;
      }

      print('✅ CUSTOMER_NOTES_NOTIFIER: Note deleted successfully');
      
      // Refresh the notes list
      await _refreshNotes(note.customerId);
    } catch (e, stackTrace) {
      print('❌ CUSTOMER_NOTES_NOTIFIER: Unexpected error deleting note: $e');
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// Refresh notes for the customer
  Future<void> refreshNotes() async {
    final currentState = state;
    if (currentState is AsyncData) {
      // Get customer ID from the notifier's argument
      final customerId = this.customerId;
      await _refreshNotes(customerId);
    }
  }

  /// Internal method to refresh notes
  Future<void> _refreshNotes(String customerId) async {
    print('🔄 CUSTOMER_NOTES_NOTIFIER: Refreshing notes for customer: $customerId');
    
    try {
      final repository = ref.read(customerNoteRepositoryProvider);
      final result = await repository.getNotesByCustomerId(customerId);
      
      if (result.isFailure) {
        print('❌ CUSTOMER_NOTES_NOTIFIER: Failed to refresh notes: ${result.error}');
        state = AsyncValue.error(result.error!, StackTrace.current);
        return;
      }
      
      print('✅ CUSTOMER_NOTES_NOTIFIER: Refreshed ${result.data!.length} notes');
      state = AsyncValue.data(result.data!);
    } catch (e, stackTrace) {
      print('❌ CUSTOMER_NOTES_NOTIFIER: Unexpected error refreshing notes: $e');
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

/// Provider for notes count by customer ID
@riverpod
class CustomerNotesCountNotifier extends _$CustomerNotesCountNotifier {
  @override
  FutureOr<int> build(String customerId) async {
    print('🔢 CUSTOMER_NOTES_COUNT: Building for customer: $customerId');
    
    final repository = ref.read(customerNoteRepositoryProvider);
    final result = await repository.getNotesCount(customerId);
    
    if (result.isFailure) {
      print('❌ CUSTOMER_NOTES_COUNT: Failed to load count: ${result.error}');
      return 0; // Return 0 instead of throwing to avoid breaking UI
    }
    
    print('✅ CUSTOMER_NOTES_COUNT: Count: ${result.data!}');
    return result.data!;
  }

  /// Refresh notes count
  Future<void> refresh() async {
    final customerId = this.customerId;
    print('🔄 CUSTOMER_NOTES_COUNT: Refreshing count for customer: $customerId');
    
    try {
      final repository = ref.read(customerNoteRepositoryProvider);
      final result = await repository.getNotesCount(customerId);
      
      if (result.isFailure) {
        print('❌ CUSTOMER_NOTES_COUNT: Failed to refresh count: ${result.error}');
        state = const AsyncValue.data(0);
        return;
      }
      
      print('✅ CUSTOMER_NOTES_COUNT: Refreshed count: ${result.data!}');
      state = AsyncValue.data(result.data!);
    } catch (e, stackTrace) {
      print('❌ CUSTOMER_NOTES_COUNT: Unexpected error refreshing count: $e');
      state = const AsyncValue.data(0);
    }
  }
}