import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:account_manager/core/constants/app_constants.dart';
import 'package:logging/logging.dart';

class SupabaseService {
  static SupabaseClient? _client;
  static Logger? _logger;
  
  static SupabaseClient get client {
    if (_client == null) {
      throw Exception('Supabase client not initialized. Call initialize() first.');
    }
    return _client!;
  }
  
  static Future<void> initialize({bool enableLogging = false}) async {
    if (enableLogging) {
      _setupLogging();
    }
    
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
      debug: enableLogging,
    );
    _client = Supabase.instance.client;
  }
  
  static void _setupLogging() {
    // Enable hierarchical logging
    hierarchicalLoggingEnabled = true;
    
    // Initialize Supabase global logger
    _logger = Logger('supabase');
    _logger!.level = Level.ALL;
    
    // Listen to all log records and print them
    _logger!.onRecord.listen((record) {
      print('[${record.level.name}] ${record.time}: ${record.message}');
    });
    
    // Setup individual package loggers for more granular control
    final supabaseFlutterLogger = Logger('supabase.supabase_flutter');
    supabaseFlutterLogger.level = Level.ALL;
    supabaseFlutterLogger.onRecord.listen((record) {
      print('[SUPABASE_FLUTTER] ${record.level.name}: ${record.time}: ${record.message}');
    });
    
    final postgrestLogger = Logger('supabase.postgrest');
    postgrestLogger.level = Level.ALL;
    postgrestLogger.onRecord.listen((record) {
      print('[POSTGREST] ${record.level.name}: ${record.time}: ${record.message}');
    });
    
    final gotrueLogger = Logger('supabase.auth');
    gotrueLogger.level = Level.ALL;
    gotrueLogger.onRecord.listen((record) {
      print('[AUTH] ${record.level.name}: ${record.time}: ${record.message}');
    });
    
    final realtimeLogger = Logger('supabase.realtime');
    realtimeLogger.level = Level.ALL;
    realtimeLogger.onRecord.listen((record) {
      print('[REALTIME] ${record.level.name}: ${record.time}: ${record.message}');
    });
    
    final storageLogger = Logger('supabase.storage');
    storageLogger.level = Level.ALL;
    storageLogger.onRecord.listen((record) {
      print('[STORAGE] ${record.level.name}: ${record.time}: ${record.message}');
    });
    
    final functionsLogger = Logger('supabase.functions');
    functionsLogger.level = Level.ALL;
    functionsLogger.onRecord.listen((record) {
      print('[FUNCTIONS] ${record.level.name}: ${record.time}: ${record.message}');
    });
  }
  
  static bool get isInitialized => _client != null;
  
  static User? get currentUser => _client?.auth.currentUser;
  
  static String? get currentUserId => currentUser?.id;
  
  static Stream<AuthState> get authStateChanges => 
      _client?.auth.onAuthStateChange ?? const Stream.empty();
  
  static bool get isAuthenticated => currentUser != null;
}

