import 'package:workmanager/workmanager.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/core/services/push_notification_api_service.dart';
import 'package:account_manager/core/constants/notification_strings.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/core/constants/enums.dart';

/// Background task service for scheduling daily payment reminders and other automated tasks
class BackgroundTaskService {
  BackgroundTaskService();

  static const String _dailyPaymentReminderTask = 'daily_payment_reminder';

  /// Initialize the background task system
  Future<void> initialize() async {
    if (kIsWeb) {
      print('ℹ️ [BackgroundTask] Skipping initialization on web platform');
      return;
    }

    try {
      await Workmanager().initialize(
        _callbackDispatcher,
        isInDebugMode: kDebugMode,
      );
      
      // Schedule daily payment reminder check
      await _scheduleDailyPaymentReminder();
      
      print('✅ [BackgroundTask] Initialized successfully');
    } catch (e) {
      print('❌ [BackgroundTask] Initialization failed: $e');
    }
  }

  /// Schedule daily payment reminder task
  Future<void> _scheduleDailyPaymentReminder() async {
    try {
      await Workmanager().registerPeriodicTask(
        'daily_payment_reminder_unique_id',
        _dailyPaymentReminderTask,
        frequency: const Duration(hours: 24), // Daily execution
        initialDelay: const Duration(minutes: 1), // Start checking 1 minute after registration
        constraints: Constraints(
          networkType: NetworkType.connected,
          requiresBatteryNotLow: false,
          requiresCharging: false,
          requiresDeviceIdle: false,
          requiresStorageNotLow: false,
        ),
      );
      
      print('✅ [BackgroundTask] Daily payment reminder scheduled');
    } catch (e) {
      print('❌ [BackgroundTask] Failed to schedule daily reminder: $e');
    }
  }


  /// Cancel all scheduled tasks
  Future<void> cancelAllTasks() async {
    if (kIsWeb) return;

    try {
      await Workmanager().cancelAll();
      print('✅ [BackgroundTask] All tasks cancelled');
    } catch (e) {
      print('❌ [BackgroundTask] Failed to cancel tasks: $e');
    }
  }

  /// Cancel specific task
  Future<void> cancelTask(String taskName) async {
    if (kIsWeb) return;

    try {
      await Workmanager().cancelByUniqueName(taskName);
      print('✅ [BackgroundTask] Task cancelled: $taskName');
    } catch (e) {
      print('❌ [BackgroundTask] Failed to cancel task $taskName: $e');
    }
  }
}

/// Background task callback dispatcher
/// This function runs in a separate isolate and must be a top-level function
@pragma('vm:entry-point')
void _callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    print('🔄 [BackgroundTask] Executing: $task');

    try {
      switch (task) {
        case BackgroundTaskService._dailyPaymentReminderTask:
          await _handleDailyPaymentReminder();
          break;
        default:
          print('⚠️ [BackgroundTask] Unknown task: $task');
          return false;
      }
      
      print('✅ [BackgroundTask] Task completed: $task');
      return true;
    } catch (e) {
      print('❌ [BackgroundTask] Task failed: $task - $e');
      return false;
    }
  });
}

/// Handle daily payment reminder background task
Future<void> _handleDailyPaymentReminder() async {
  try {
    print('🔔 [BackgroundTask] Checking for unpaid customers...');
    
    // Note: In background tasks, we need to reinitialize services
    // This is a simplified version - in production, you might want to
    // store data in SharedPreferences or use a lightweight approach
    
    // For now, we'll send a generic reminder notification
    // The actual implementation would require setting up dependency injection
    // for background tasks or using a simpler approach
    
    final notificationService = PushNotificationApiService();
    
    // Send a generic daily reminder to check the app
    await notificationService.sendToAllUsers(
      title: NotificationStrings.dailyReminderTitle,
      message: NotificationStrings.dailyReminderMessage,
      data: {
        'type': 'daily_check',
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
    
    print('✅ [BackgroundTask] Daily payment reminder sent');
  } catch (e) {
    print('❌ [BackgroundTask] Daily reminder failed: $e');
    rethrow;
  }
}


/// Utility class for background task integration with main app
class BackgroundTaskHelper {
  /// Check for unpaid customers and send notifications (called from main app)
  static Future<void> checkAndNotifyUnpaidCustomers(
    AccountRepository accountRepository,
    PushNotificationApiService notificationService,
  ) async {
    try {
      print('🔍 [BackgroundTask] Checking for unpaid customers in main app...');
      
      // Get all accounts
      final accounts = await accountRepository.getAccounts();
      final List<CustomerEntity> allUnpaidCustomers = [];
      
      // Collect unpaid customers from all accounts
      for (final account in accounts) {
        final customers = await accountRepository.getCustomersForAccount(account.id);
        final unpaidCustomers = customers.where((customer) => 
          customer.paymentStatus == PaymentStatus.due || 
          customer.paymentStatus == PaymentStatus.partial
        ).toList();
        
        allUnpaidCustomers.addAll(unpaidCustomers);
      }
      
      if (allUnpaidCustomers.isNotEmpty) {
        await notificationService.sendPaymentReminders(allUnpaidCustomers);
        print('✅ [BackgroundTask] Found and notified ${allUnpaidCustomers.length} unpaid customers');
      } else {
        print('ℹ️ [BackgroundTask] No unpaid customers found');
      }
    } catch (e) {
      print('❌ [BackgroundTask] Error checking unpaid customers: $e');
      rethrow;
    }
  }
}

/// Provider for BackgroundTaskService
final backgroundTaskServiceProvider = Provider<BackgroundTaskService>((ref) {
  return BackgroundTaskService();
});