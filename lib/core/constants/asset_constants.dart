//lib/core/constants/asset_constants.dart

class AssetConstants {
  // Base Paths
  static const String _imagesPath = 'assets/images';
  static const String _iconsPath = 'assets/icons';
  static const String _animationsPath = 'assets/animations';
  
  // Onboarding Images
  static const String welcomeImage = '$_imagesPath/welcome.png';
  static const String babyIllustration = '$_imagesPath/baby_illustration.png';
  static const String momBabyIllustration = '$_imagesPath/mom_baby.png';
  
  // Icons
  static const String feedingIcon = '$_iconsPath/feeding.png';
  static const String sleepIcon = '$_iconsPath/sleep.png';
  static const String medicineIcon = '$_iconsPath/medicine.png';
  static const String milestoneIcon = '$_iconsPath/milestone.png';
  static const String vaccineIcon = '$_iconsPath/vaccine.png';
  static const String doctorIcon = '$_iconsPath/doctor.png';
  static const String calendarIcon = '$_iconsPath/calendar.png';
  static const String chatbotIcon = '$_iconsPath/chatbot.png';
  
  // Empty State Images
  static const String emptyTrackerImage = '$_imagesPath/empty_tracker.png';
  static const String emptyCalendarImage = '$_imagesPath/empty_calendar.png';
  static const String noChatImage = '$_imagesPath/no_chat.png';
  
  // Error Images
  static const String errorImage = '$_imagesPath/error.png';
  static const String noInternetImage = '$_imagesPath/no_internet.png';
  
  // Lottie Animations (optional)
  static const String loadingAnimation = '$_animationsPath/loading.json';
  static const String successAnimation = '$_animationsPath/success.json';
  static const String celebrationAnimation = '$_animationsPath/celebration.json';
  
  // App Logo
  static const String appLogo = '$_imagesPath/logo.png';
  static const String appLogoWhite = '$_imagesPath/logo_white.png';
  
  // Placeholder Images
  static const String profilePlaceholder = '$_imagesPath/profile_placeholder.png';
  static const String babyPlaceholder = '$_imagesPath/baby_placeholder.png';
  
  // Helper method to check if asset exists
  static String getAssetPath(String assetName) {
    return '$_imagesPath/$assetName';
  }
}