class AppConstants {
  // Supabase Configuration (with fallback for web testing)
  static const String supabaseUrl = String.fromEnvironment("SUPABASE_URL", 
    defaultValue: "https://vudbmzmjaglbqtuwztmw.supabase.co");
  static const String supabaseAnonKey = String.fromEnvironment("SUPABASE_ANON_KEY",
    defaultValue: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZ1ZGJtem1qYWdsYnF0dXd6dG13Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY0MDA5MjMsImV4cCI6MjA3MTk3NjkyM30.CWjf9LoYybUJNeRMRrER2f0eseVHy2ckrInb4IHRRgM");
  
  // OneSignal Configuration (loaded from environment variables)
  static const String oneSignalAppId = String.fromEnvironment("ONESIGNAL_APP_ID",
    defaultValue: "b5e2944b-51a4-4148-95c7-955c3423cfcb");
  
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


