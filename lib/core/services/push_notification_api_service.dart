import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:account_manager/core/constants/app_constants.dart';
import 'package:account_manager/core/constants/notification_strings.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Service for sending push notifications via OneSignal REST API
class PushNotificationApiService {
  PushNotificationApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: 'https://api.onesignal.com',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Key $_restApiKey',
      },
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ));

    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => print('🔔 [OneSignal API] $obj'),
      ));
    }
  }

  late final Dio _dio;
  
  static const String _appId = AppConstants.oneSignalAppId;
  static const String _restApiKey = 'os_v2_app_wxrjis2ruraurfohsvodii6pzo5kb5sjqdhejamhik4cekvjcr36tjpps5qrckgmshlfa5zfdaxhhdjcvdzqq3eint3f4jsqxbzdbya';

  /// Send notification to all users who have the app installed
  Future<void> sendToAllUsers({
    required String title,
    required String message,
    Map<String, dynamic>? data,
  }) async {
    try {
      final requestData = {
        'app_id': _appId,
        'headings': {'en': title},
        'contents': {'en': message},
        'included_segments': ['All'],
        if (data != null) 'data': data,
        'priority': 10, // High priority for instant delivery
      };

      final response = await _dio.post('/api/v1/notifications', data: requestData);
      
      if (response.statusCode == 200) {
        print('✅ [OneSignal] Notification sent successfully: ${response.data}');
      } else {
        throw Exception('Failed to send notification: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [OneSignal] Error sending notification: $e');
      rethrow;
    }
  }

  /// Send daily payment reminder notifications for unpaid customers
  Future<void> sendPaymentReminders(List<CustomerEntity> unpaidCustomers) async {
    if (unpaidCustomers.isEmpty) {
      print('ℹ️ [OneSignal] No unpaid customers found, skipping payment reminders');
      return;
    }

    try {
      // Group customers by account for better notification organization
      final customersByAccount = <String, List<CustomerEntity>>{};
      for (final customer in unpaidCustomers) {
        customersByAccount.putIfAbsent(customer.accountId, () => []).add(customer);
      }

      // Send consolidated notification for all unpaid customers
      final unpaidCount = unpaidCustomers.length;
      final accountCount = customersByAccount.length;
      
      final title = NotificationStrings.paymentReminderTitle;
      final message = unpaidCount == 1 
          ? NotificationStrings.paymentReminderSingle.replaceAll('{customerName}', unpaidCustomers.first.customerName)
          : NotificationStrings.paymentReminderMultiple(unpaidCount, accountCount);

      // Create detailed data for navigation
      final data = {
        'type': 'payment_reminder',
        'unpaid_count': unpaidCount,
        'account_count': accountCount,
        'customer_ids': unpaidCustomers.map((c) => c.id).toList(),
        'timestamp': DateTime.now().toIso8601String(),
      };

      await sendToAllUsers(
        title: title,
        message: message,
        data: data,
      );

      print('✅ [OneSignal] Payment reminder sent for $unpaidCount customers');
    } catch (e) {
      print('❌ [OneSignal] Error sending payment reminders: $e');
      rethrow;
    }
  }

  /// Send notification when a new account is created
  Future<void> sendNewAccountNotification(AccountEntity account) async {
    try {
      final title = NotificationStrings.newAccountTitle;
      final message = NotificationStrings.newAccountMessage(account.accountType.name, account.email);
      
      final data = {
        'type': 'new_account',
        'account_id': account.id,
        'account_email': account.email,
        'account_type': account.accountType.name,
        'timestamp': DateTime.now().toIso8601String(),
      };

      await sendToAllUsers(
        title: title,
        message: message,
        data: data,
      );

      print('✅ [OneSignal] New account notification sent for: ${account.email}');
    } catch (e) {
      print('❌ [OneSignal] Error sending new account notification: $e');
      rethrow;
    }
  }

  /// Send notification when a new customer is added to an account
  Future<void> sendNewCustomerNotification(CustomerEntity customer, AccountEntity account) async {
    try {
      final title = NotificationStrings.newCustomerTitle;
      final message = NotificationStrings.newCustomerMessage(customer.customerName, account.email, customer.slotNumber);
      
      final data = {
        'type': 'new_customer',
        'customer_id': customer.id,
        'customer_name': customer.customerName,
        'account_id': account.id,
        'account_email': account.email,
        'slot_number': customer.slotNumber,
        'timestamp': DateTime.now().toIso8601String(),
      };

      await sendToAllUsers(
        title: title,
        message: message,
        data: data,
      );

      print('✅ [OneSignal] New customer notification sent for: ${customer.customerName}');
    } catch (e) {
      print('❌ [OneSignal] Error sending new customer notification: $e');
      rethrow;
    }
  }

  /// Send custom notification with full control over content
  Future<void> sendCustomNotification({
    required String title,
    required String message,
    required String notificationType,
    Map<String, dynamic>? additionalData,
    List<String>? targetUserIds,
  }) async {
    try {
      final data = {
        'type': notificationType,
        'timestamp': DateTime.now().toIso8601String(),
        if (additionalData != null) ...additionalData,
      };

      final requestData = {
        'app_id': _appId,
        'headings': {'en': title},
        'contents': {'en': message},
        'data': data,
        'priority': 10,
        // Target specific users or all users
        if (targetUserIds != null && targetUserIds.isNotEmpty)
          'include_external_user_ids': targetUserIds
        else
          'included_segments': ['All'],
      };

      final response = await _dio.post('/api/v1/notifications', data: requestData);
      
      if (response.statusCode == 200) {
        print('✅ [OneSignal] Custom notification sent successfully');
      } else {
        throw Exception('Failed to send notification: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [OneSignal] Error sending custom notification: $e');
      rethrow;
    }
  }

}

/// Provider for PushNotificationApiService
final pushNotificationApiServiceProvider = Provider<PushNotificationApiService>((ref) {
  return PushNotificationApiService();
});