import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:account_manager/core/services/supabase_service.dart';

part 'supabase_provider.g.dart';

/// Provider for Supabase service singleton
@riverpod
SupabaseServiceWrapper supabaseService(SupabaseServiceRef ref) {
  // Return a wrapper instance that provides access to static methods
  return SupabaseServiceWrapper();
}

/// Wrapper class to provide instance access to static SupabaseService methods
class SupabaseServiceWrapper {
  SupabaseClient get client => SupabaseService.client;
  User? get currentUser => SupabaseService.currentUser;
  String? get currentUserId => SupabaseService.currentUserId;
  bool get isInitialized => SupabaseService.isInitialized;
  bool get isAuthenticated => SupabaseService.isAuthenticated;
  Stream<AuthState> get authStateChanges => SupabaseService.authStateChanges;
}