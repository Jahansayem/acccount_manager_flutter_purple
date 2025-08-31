import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:account_manager/core/providers/providers.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OneSignalService {
  final AccountRepository _accountRepository;
  final SupabaseClient _supabaseClient;
  final Ref _ref;

  OneSignalService(this._accountRepository, this._supabaseClient, this._ref);

  Future<void> initPlatformState() async {
    OneSignal.Notifications.addClickListener((event) {
      print("NOTIFICATION CLICKED HANDLER CALLED: ${event}");
      // TODO: Implement navigation based on notification data
    });

    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      print("FOREGROUND HANDLER CALLED: ${event}");
      // Display the notification
      event.preventDefault();
      event.notification.display();
    });

    // Set the user ID for OneSignal based on Supabase auth
    final userId = _supabaseClient.auth.currentUser?.id;
    if (userId != null) {
      OneSignal.login(userId);
      print("OneSignal External ID set: $userId");
    }
  }

  // Method to check for expiring accounts and send notifications
  Future<void> checkForExpiringAccounts() async {
    final userId = _supabaseClient.auth.currentUser?.id;
    if (userId == null) return;

    final accounts = await _accountRepository.getAccounts();
    final warningDays = 3; // TODO: Get from business settings

    for (var account in accounts) {
      if (account.isExpiringSoon && account.daysRemaining <= warningDays) {
        // TODO: Implement proper notification sending
        // OneSignal notification would be sent via backend or different method
        print("Sent expiry notification for account: ${account.email}");
      }

      // Note: Customers are managed separately, not as part of account entity
      // This would need to be implemented with a customer repository
    }
  }
}

final oneSignalServiceProvider = Provider<OneSignalService>((ref) {
  return OneSignalService(ref.read(accountRepositoryProvider),
      ref.read(supabaseClientProvider), ref);
});
