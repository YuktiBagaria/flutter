//lib/core/utils/validators.dart
class Validators {
  // Email Validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    
    return null;
  }

  // Password Validation
  static String? validatePassword(String? value, {int minLength = 8}) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < minLength) {
      return 'Password must be at least $minLength characters';
    }
    
    // Check for at least one uppercase letter
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    
    // Check for at least one lowercase letter
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }
    
    // Check for at least one digit
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    
    // Check for at least one special character
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain at least one special character';
    }
    
    return null;
  }

  // Confirm Password Validation
  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    
    if (value != password) {
      return 'Passwords do not match';
    }
    
    return null;
  }

  // Name Validation
  static String? validateName(String? value, {String fieldName = 'Name'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    
    if (value.length < 2) {
      return '$fieldName must be at least 2 characters';
    }
    
    if (value.length > 50) {
      return '$fieldName must not exceed 50 characters';
    }
    
    // Only letters and spaces
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
      return '$fieldName should only contain letters';
    }
    
    return null;
  }

  // Phone Number Validation
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    
    // Remove all non-digit characters
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    
    if (digitsOnly.length < 10) {
      return 'Phone number must be at least 10 digits';
    }
    
    return null;
  }

  // Baby DOB Validation (must be in the past, not more than 2 years old for postpartum)
  static String? validateBabyDOB(DateTime? value) {
    if (value == null) {
      return 'Baby\'s date of birth is required';
    }
    
    final now = DateTime.now();
    
    // Check if date is in the future
    if (value.isAfter(now)) {
      return 'Date cannot be in the future';
    }
    
    // Check if baby is older than 2 years (typical postpartum period)
    final twoYearsAgo = now.subtract(const Duration(days: 730));
    if (value.isBefore(twoYearsAgo)) {
      return 'This app is designed for babies up to 2 years old';
    }
    
    return null;
  }

  // Date Validation (general)
  static String? validateDate(DateTime? value, {String fieldName = 'Date'}) {
    if (value == null) {
      return '$fieldName is required';
    }
    
    return null;
  }

  // Required Field Validation
  static String? validateRequired(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    
    return null;
  }

  // Number Validation
  static String? validateNumber(String? value, {
    String fieldName = 'Value',
    double? min,
    double? max,
  }) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    
    final number = double.tryParse(value);
    if (number == null) {
      return '$fieldName must be a valid number';
    }
    
    if (min != null && number < min) {
      return '$fieldName must be at least $min';
    }
    
    if (max != null && number > max) {
      return '$fieldName must not exceed $max';
    }
    
    return null;
  }

  // Integer Validation
  static String? validateInteger(String? value, {
    String fieldName = 'Value',
    int? min,
    int? max,
  }) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    
    final number = int.tryParse(value);
    if (number == null) {
      return '$fieldName must be a whole number';
    }
    
    if (min != null && number < min) {
      return '$fieldName must be at least $min';
    }
    
    if (max != null && number > max) {
      return '$fieldName must not exceed $max';
    }
    
    return null;
  }

  // Duration/Time Validation (for feeding/sleep tracking)
  static String? validateDuration(String? value) {
    if (value == null || value.isEmpty) {
      return 'Duration is required';
    }
    
    final minutes = int.tryParse(value);
    if (minutes == null) {
      return 'Duration must be a number';
    }
    
    if (minutes <= 0) {
      return 'Duration must be greater than 0';
    }
    
    if (minutes > 1440) { // 24 hours
      return 'Duration seems too long (max 24 hours)';
    }
    
    return null;
  }

  // Medicine Dosage Validation
  static String? validateDosage(String? value) {
    if (value == null || value.isEmpty) {
      return 'Dosage is required';
    }
    
    if (value.trim().length < 2) {
      return 'Please enter a valid dosage (e.g., 5ml, 1 tablet)';
    }
    
    return null;
  }

  // Notes/Comments Validation (optional but limited length)
  static String? validateNotes(String? value, {int maxLength = 500}) {
    if (value == null || value.isEmpty) {
      return null; // Notes are optional
    }
    
    if (value.length > maxLength) {
      return 'Notes must not exceed $maxLength characters';
    }
    
    return null;
  }

  // URL Validation
  static String? validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return null; // URL is optional
    }
    
    final urlPattern = RegExp(
      r'^(https?:\/\/)?([\da-z\.-]+)\.([a-z\.]{2,6})([\/\w \.-]*)*\/?$',
    );
    
    if (!urlPattern.hasMatch(value)) {
      return 'Please enter a valid URL';
    }
    
    return null;
  }

  // Dropdown Selection Validation
  static String? validateDropdown(String? value, {String fieldName = 'Selection'}) {
    if (value == null || value.isEmpty || value == 'Select') {
      return 'Please select a $fieldName';
    }
    
    return null;
  }
}