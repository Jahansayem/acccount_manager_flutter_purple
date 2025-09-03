/// Central location for all push notification text strings
/// This file contains all notification titles and messages used throughout the app
class NotificationStrings {
  // Payment Reminder Notifications
  static const String paymentReminderTitle = '💰 Payment Due';
  static const String paymentReminderSingle = 'Subscription payment is due for {customerName}';
  static String paymentReminderMultiple(int unpaidCount, int accountCount) => 
    '$unpaidCount subscriptions across $accountCount accounts need payment';

  // Account Management Notifications  
  static const String newAccountTitle = '🆕 Account Created';
  static String newAccountMessage(String accountType, String email) => 
    'New $accountType subscription added: $email';

  // Customer Management Notifications
  static const String newCustomerTitle = '👤 Customer Added';
  static String newCustomerMessage(String customerName, String accountEmail, int slotNumber) => 
    '$customerName subscribed to $accountEmail (Slot $slotNumber)';

  // Daily Reminders
  static const String dailyReminderTitle = '⏰ Daily Check';
  static const String dailyReminderMessage = 'Review your subscriptions and check for due payments';

}