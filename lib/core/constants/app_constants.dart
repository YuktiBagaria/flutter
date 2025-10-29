class AppConstants {
  static const String appName = 'Postpartum Care';
  static const String appVersion = '1.0.0';
  
  // Firebase Collections (ONLY 3!)
  static const String usersCollection = 'users';
  static const String feedingCollection = 'feedings';
  static const String sleepCollection = 'sleeps';
  
  // Countries (for vaccine schedules)
  static const List<String> countries = [
    'India',
    'United States',
    'United Kingdom',
    'Canada',
    'Australia',
  ];
  
  // Feeding Types (SIMPLE)
  static const List<String> feedingTypes = [
    'Breastfeeding',
    'Bottle',
  ];
  
  // App Limits
  static const int maxChatHistory = 20; // Keep chat light
  static const int feedingReminderHours = 3; // Remind every 3 hours
  static const int maxAgeWeeks = 6; // First 6 weeks postpartum focus
}