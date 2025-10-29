class AppException implements Exception {
  final String message;
  final String? code;

  AppException(this.message, {this.code});

  @override
  String toString() => 'AppException: $message${code != null ? ' (Code: $code)' : ''}';
}

/// Authentication Exceptions
class AuthException extends AppException {
  AuthException(super.message, {super.code});

  factory AuthException.invalidCredentials() {
    return AuthException('Invalid email or password', code: 'invalid-credentials');
  }

  factory AuthException.userNotFound() {
    return AuthException('No user found with this email', code: 'user-not-found');
  }

  factory AuthException.emailAlreadyInUse() {
    return AuthException('An account already exists with this email', code: 'email-already-in-use');
  }

  factory AuthException.weakPassword() {
    return AuthException('Password is too weak', code: 'weak-password');
  }
}

/// Network Exceptions
class ApiException extends AppException {
  ApiException(super.message, {super.code});

  factory ApiException.noInternet() {
    return ApiException('No internet connection', code: 'no-internet');
  }

  factory ApiException.timeout() {
    return ApiException('Request timed out', code: 'timeout');
  }
}

/// Firebase Exceptions
class FirebaseException extends AppException {
  FirebaseException(super.message, {super.code});

  factory FirebaseException.permissionDenied() {
    return FirebaseException('Permission denied', code: 'permission-denied');
  }
}

/// Notification Exceptions
class NotificationException extends AppException {
  NotificationException(super.message, {super.code});

  factory NotificationException.permissionDenied() {
    return NotificationException('Notification permission denied', code: 'permission-denied');
  }

  factory NotificationException.scheduleFailed() {
    return NotificationException('Failed to schedule notification', code: 'schedule-failed');
  }
}