class AppConfig {
  // Environment
  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: 'development',
  );
  
  static bool get isDevelopment => environment == 'development';
  static bool get isProduction => environment == 'production';
  
  // OpenAI API Key (use environment variable in production!)
  static const String openAiApiKey = String.fromEnvironment(
    'OPENAI_API_KEY',
    defaultValue: 'your-openai-api-key-here',
  );
  
  // App Settings
  static const int sessionTimeoutMinutes = 30;
  static const int maxChatMessages = 20;
  
  // Date Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'MMM dd, yyyy hh:mm a';
  
  // Validation
  static const int minPasswordLength = 8;
  
  // Feature Flags
  static const bool enableNotifications = true;
}