//lib/core/errors/exceptions.dart

/// Base App Exception
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  AppException(this.message, {this.code, this.details});

  @override
  String toString() {
    return 'AppException: $message${code != null ? ' (Code: $code)' : ''}';
  }
}

/// Authentication Exceptions
class AuthException extends AppException {
  AuthException(super.message, {super.code, super.details});

  factory AuthException.invalidCredentials() {
    return AuthException(
      'Invalid email or password',
      code: 'invalid-credentials',
    );
  }

  factory AuthException.userNotFound() {
    return AuthException(
      'No user found with this email',
      code: 'user-not-found',
    );
  }

  factory AuthException.userDisabled() {
    return AuthException(
      'This account has been disabled',
      code: 'user-disabled',
    );
  }

  factory AuthException.emailAlreadyInUse() {
    return AuthException(
      'An account already exists with this email',
      code: 'email-already-in-use',
    );
  }

  factory AuthException.weakPassword() {
    return AuthException(
      'Password is too weak. Please use a stronger password',
      code: 'weak-password',
    );
  }

  factory AuthException.tooManyRequests() {
    return AuthException(
      'Too many login attempts. Please try again later',
      code: 'too-many-requests',
    );
  }

  factory AuthException.operationNotAllowed() {
    return AuthException(
      'This operation is not allowed',
      code: 'operation-not-allowed',
    );
  }

  factory AuthException.sessionExpired() {
    return AuthException(
      'Your session has expired. Please log in again',
      code: 'session-expired',
    );
  }

  factory AuthException.unknown() {
    return AuthException(
      'An unknown authentication error occurred',
      code: 'unknown',
    );
  }
}

/// Network/API Exceptions
class ApiException extends AppException {
  final int? statusCode;

  ApiException(
    super.message, {
    this.statusCode,
    super.code,
    super.details,
  });

  factory ApiException.noInternet() {
    return ApiException(
      'No internet connection. Please check your network',
      code: 'no-internet',
    );
  }

  factory ApiException.timeout() {
    return ApiException(
      'Request timed out. Please try again',
      code: 'timeout',
    );
  }

  factory ApiException.serverError() {
    return ApiException(
      'Server error. Please try again later',
      code: 'server-error',
      statusCode: 500,
    );
  }

  factory ApiException.notFound() {
    return ApiException(
      'Resource not found',
      code: 'not-found',
      statusCode: 404,
    );
  }

  factory ApiException.unauthorized() {
    return ApiException(
      'Unauthorized access. Please log in again',
      code: 'unauthorized',
      statusCode: 401,
    );
  }

  factory ApiException.forbidden() {
    return ApiException(
      'You do not have permission to access this resource',
      code: 'forbidden',
      statusCode: 403,
    );
  }

  factory ApiException.badRequest() {
    return ApiException(
      'Invalid request. Please check your input',
      code: 'bad-request',
      statusCode: 400,
    );
  }
}

/// Firebase Exceptions
class FirebaseException extends AppException {
  FirebaseException(super.message, {super.code, super.details});

  factory FirebaseException.permissionDenied() {
    return FirebaseException(
      'Permission denied. Please check your access rights',
      code: 'permission-denied',
    );
  }

  factory FirebaseException.unavailable() {
    return FirebaseException(
      'Service temporarily unavailable. Please try again',
      code: 'unavailable',
    );
  }

  factory FirebaseException.dataLoss() {
    return FirebaseException(
      'Data loss detected. Please contact support',
      code: 'data-loss',
    );
  }

  factory FirebaseException.alreadyExists() {
    return FirebaseException(
      'This record already exists',
      code: 'already-exists',
    );
  }

  factory FirebaseException.notFound() {
    return FirebaseException(
      'Record not found',
      code: 'not-found',
    );
  }
}

/// OpenAI/AI Service Exceptions
class AiException extends AppException {
  AiException(super.message, {super.code, super.details});

  factory AiException.rateLimitExceeded() {
    return AiException(
      'Too many requests. Please wait a moment',
      code: 'rate-limit-exceeded',
    );
  }

  factory AiException.invalidApiKey() {
    return AiException(
      'Invalid API key. Please contact support',
      code: 'invalid-api-key',
    );
  }

  factory AiException.serviceUnavailable() {
    return AiException(
      'AI service is temporarily unavailable',
      code: 'service-unavailable',
    );
  }

  factory AiException.contentFiltered() {
    return AiException(
      'Response was filtered due to content policy',
      code: 'content-filtered',
    );
  }

  factory AiException.contextLengthExceeded() {
    return AiException(
      'Conversation is too long. Please start a new chat',
      code: 'context-length-exceeded',
    );
  }

  factory AiException.streamError() {
    return AiException(
      'Error streaming response. Please try again',
      code: 'stream-error',
    );
  }
}

/// Storage Exceptions
class StorageException extends AppException {
  StorageException(super.message, {super.code, super.details});

  factory StorageException.uploadFailed() {
    return StorageException(
      'Failed to upload file. Please try again',
      code: 'upload-failed',
    );
  }

  factory StorageException.downloadFailed() {
    return StorageException(
      'Failed to download file. Please try again',
      code: 'download-failed',
    );
  }

  factory StorageException.insufficientSpace() {
    return StorageException(
      'Insufficient storage space',
      code: 'insufficient-space',
    );
  }

  factory StorageException.fileNotFound() {
    return StorageException(
      'File not found',
      code: 'file-not-found',
    );
  }

  factory StorageException.invalidFileType() {
    return StorageException(
      'Invalid file type',
      code: 'invalid-file-type',
    );
  }
}

/// Validation Exceptions
class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  ValidationException(
    super.message, {
    this.fieldErrors,
    super.code,
    super.details,
  });

  factory ValidationException.invalidInput(String field) {
    return ValidationException(
      'Invalid input for $field',
      code: 'invalid-input',
    );
  }

  factory ValidationException.requiredField(String field) {
    return ValidationException(
      '$field is required',
      code: 'required-field',
    );
  }

  factory ValidationException.multipleErrors(Map<String, String> errors) {
    return ValidationException(
      'Please fix the validation errors',
      fieldErrors: errors,
      code: 'multiple-errors',
    );
  }
}

/// Cache Exceptions
class CacheException extends AppException {
  CacheException(super.message, {super.code, super.details});

  factory CacheException.readError() {
    return CacheException(
      'Failed to read from cache',
      code: 'cache-read-error',
    );
  }

  factory CacheException.writeError() {
    return CacheException(
      'Failed to write to cache',
      code: 'cache-write-error',
    );
  }

  factory CacheException.notFound() {
    return CacheException(
      'Data not found in cache',
      code: 'cache-not-found',
    );
  }
}

/// Notification Exceptions
class NotificationException extends AppException {
  NotificationException(super.message, {super.code, super.details});

  factory NotificationException.permissionDenied() {
    return NotificationException(
      'Notification permission denied',
      code: 'permission-denied',
    );
  }

  factory NotificationException.scheduleFailed() {
    return NotificationException(
      'Failed to schedule notification',
      code: 'schedule-failed',
    );
  }
}

/// PDF/Export Exceptions
class ExportException extends AppException {
  ExportException(super.message, {super.code, super.details});

  factory ExportException.generationFailed() {
    return ExportException(
      'Failed to generate export file',
      code: 'generation-failed',
    );
  }

  factory ExportException.noDataAvailable() {
    return ExportException(
      'No data available to export',
      code: 'no-data',
    );
  }

  factory ExportException.saveFailed() {
    return ExportException(
      'Failed to save export file',
      code: 'save-failed',
    );
  }
}

/// Unknown/Generic Exception
class UnknownException extends AppException {
  UnknownException([String message = 'An unexpected error occurred'])
      : super(message, code: 'unknown');
}