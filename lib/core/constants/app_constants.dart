class AppConstants {
  // Supabase Configuration (loaded from environment variables)
  static const String supabaseUrl = String.fromEnvironment("SUPABASE_URL");
  static const String supabaseAnonKey = String.fromEnvironment("SUPABASE_ANON_KEY");
  
  // OneSignal Configuration (loaded from environment variables)
  static const String oneSignalAppId = String.fromEnvironment("ONESIGNAL_APP_ID");
  
  // App Configuration
  static const String appName = 'Account Manager';
  static const String appVersion = '1.0.0';
  
  // Database Tables
  static const String accountsTable = 'accounts';
  static const String customersTable = 'customers';
  static const String platformsTable = 'platforms';
  static const String businessSettingsTable = 'business_settings';
  static const String financialRecordsTable = 'financial_records';
  static const String expenseCategoriesTable = 'expense_categories';
  
  // Shared Account Configuration
  static const int maxCustomersPerSharedAccount = 8;
  
  // Default Duration Options (in days)
  static const List<int> defaultDurationOptions = [15, 30, 90];
  
  // Currency
  static const String defaultCurrency = 'BDT';
  
  // Notification Settings
  static const int expiryWarningDays = 3;
  static const int renewalReminderDays = 1;
}


