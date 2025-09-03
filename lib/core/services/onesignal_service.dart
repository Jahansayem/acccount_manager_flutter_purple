import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:account_manager/core/providers/providers.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:account_manager/core/services/push_notification_api_service.dart';
import 'package:account_manager/core/services/background_task_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

class OneSignalService {
  OneSignalService(
    this._accountRepository, 
    this._supabaseClient, 
    this._ref,
    this._pushNotificationApiService,
    this._backgroundTaskService,
  );
  final AccountRepository _accountRepository;
  final SupabaseClient _supabaseClient;
  final Ref _ref;
  final PushNotificationApiService _pushNotificationApiService;
  final BackgroundTaskService _backgroundTaskService;

  Future<void> initPlatformState() async {
    // Skip OneSignal initialization on web platform
    if (kIsWeb) {
      print('ℹ️ [OneSignal] Skipping initialization on web platform');
      return;
    }

    try {
      OneSignal.Notifications.addClickListener((event) {
        print('🔔 [OneSignal] Notification clicked: $event');
        _handleNotificationClick(event);
      });

      OneSignal.Notifications.addForegroundWillDisplayListener((event) {
        print('🔔 [OneSignal] Foreground notification: $event');
        // Display the notification
        event.preventDefault();
        event.notification.display();
      });

      // Set the user ID for OneSignal based on Supabase auth
      final userId = _supabaseClient.auth.currentUser?.id;
      if (userId != null) {
        OneSignal.login(userId);
        print('✅ [OneSignal] External ID set: $userId');
      }

      // Initialize background tasks for daily reminders
      await _backgroundTaskService.initialize();
      
      // Perform immediate payment check on app launch
      await _performLaunchTimePaymentCheck();
      
      print('✅ [OneSignal] Initialization completed successfully');
    } catch (e) {
      print('❌ [OneSignal] Error during initialization: $e');
    }
  }

  /// Perform payment check immediately when app launches
  Future<void> _performLaunchTimePaymentCheck() async {
    if (kIsWeb) return;

    try {
      await BackgroundTaskHelper.checkAndNotifyUnpaidCustomers(
        _accountRepository,
        _pushNotificationApiService,
      );
    } catch (e) {
      print('❌ [OneSignal] Launch time payment check failed: $e');
    }
  }

  /// Handle notification click events
  void _handleNotificationClick(OSNotificationClickEvent event) {
    try {
      final data = event.notification.additionalData;
      if (data == null) return;

      final notificationType = data['type'] as String?;
      print('🔔 [OneSignal] Handling notification type: $notificationType');

      switch (notificationType) {
        case 'payment_reminder':
          _handlePaymentReminderClick(data);
          break;
        case 'new_account':
          _handleNewAccountClick(data);
          break;
        case 'new_customer':
          _handleNewCustomerClick(data);
          break;
        default:
          print('⚠️ [OneSignal] Unknown notification type: $notificationType');
      }
    } catch (e) {
      print('❌ [OneSignal] Error handling notification click: $e');
    }
  }

  /// Handle payment reminder notification clicks
  void _handlePaymentReminderClick(Map<String, dynamic> data) {
    try {
      final unpaidCount = data['unpaid_count'] as int?;
      print('💰 [OneSignal] Payment reminder clicked - $unpaidCount unpaid customers');
      
      // TODO: Navigate to payments/customers page
      // This would typically use GoRouter to navigate to a specific page
    } catch (e) {
      print('❌ [OneSignal] Error handling payment reminder click: $e');
    }
  }

  /// Handle new account notification clicks
  void _handleNewAccountClick(Map<String, dynamic> data) {
    try {
      final accountId = data['account_id'] as String?;
      final accountEmail = data['account_email'] as String?;
      print('🆕 [OneSignal] New account clicked - $accountEmail');
      
      // TODO: Navigate to account details page
    } catch (e) {
      print('❌ [OneSignal] Error handling new account click: $e');
    }
  }

  /// Handle new customer notification clicks
  void _handleNewCustomerClick(Map<String, dynamic> data) {
    try {
      final customerName = data['customer_name'] as String?;
      final accountEmail = data['account_email'] as String?;
      print('👤 [OneSignal] New customer clicked - $customerName in $accountEmail');
      
      // TODO: Navigate to customer details page
    } catch (e) {
      print('❌ [OneSignal] Error handling new customer click: $e');
    }
  }

  /// Send notification when new account is created
  Future<void> notifyNewAccountCreated(AccountEntity account) async {
    if (kIsWeb) return;

    try {
      await _pushNotificationApiService.sendNewAccountNotification(account);
      print('✅ [OneSignal] New account notification sent for: ${account.email}');
    } catch (e) {
      print('❌ [OneSignal] Failed to send new account notification: $e');
    }
  }

  /// Send notification when new customer is added
  Future<void> notifyNewCustomerAdded(CustomerEntity customer, AccountEntity account) async {
    if (kIsWeb) return;

    try {
      await _pushNotificationApiService.sendNewCustomerNotification(customer, account);
      print('✅ [OneSignal] New customer notification sent for: ${customer.customerName}');
    } catch (e) {
      print('❌ [OneSignal] Failed to send new customer notification: $e');
    }
  }


  /// Manually trigger payment reminder check
  Future<void> checkUnpaidCustomers() async {
    if (kIsWeb) return;

    try {
      await BackgroundTaskHelper.checkAndNotifyUnpaidCustomers(
        _accountRepository,
        _pushNotificationApiService,
      );
    } catch (e) {
      print('❌ [OneSignal] Manual payment check failed: $e');
    }
  }
}

final oneSignalServiceProvider = Provider<OneSignalService>((ref) {
  return OneSignalService(
    ref.read(accountRepositoryProvider),
    ref.read(supabaseClientProvider), 
    ref,
    ref.read(pushNotificationApiServiceProvider),
    ref.read(backgroundTaskServiceProvider),
  );
});
