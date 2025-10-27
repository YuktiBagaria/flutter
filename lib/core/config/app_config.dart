// lib/core/config/app_config.dart
class AppConfig {
  // Environment (use for dev/prod switching)
  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: 'development',
  );
  
  static bool get isDevelopment => environment == 'development';
  static bool get isProduction => environment == 'production';
  
  // Firebase Config (add your actual values)
  static const String firebaseApiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
    defaultValue: 'your-firebase-api-key',
  );
  
  // OpenAI Config
  static const String openAiApiKey = String.fromEnvironment(
    'OPENAI_API_KEY',
    defaultValue: 'your-openai-api-key',
  );
  
  static const String openAiModel = 'gpt-4-turbo-preview';
  static const int maxTokens = 1000;
  static const double temperature = 0.7;
  
  // App Settings
  static const int sessionTimeoutMinutes = 30;
  static const int maxChatHistoryMessages = 50;
  static const int notificationReminderMinutes = 30;
  
  // Pagination
  static const int itemsPerPage = 20;
  
  // Cache Duration
  static const Duration cacheExpiration = Duration(hours: 24);
  
  // Date Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'MMM dd, yyyy hh:mm a';
  
  // Validation Rules
  static const int minPasswordLength = 8;
  static const int maxNameLength = 50;
  
  // Feature Flags
  static const bool enableAnalytics = true;
  static const bool enableCrashReporting = true;
  static const bool enableNotifications = true;
  
  // API Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration chatStreamTimeout = Duration(seconds: 60);
}