// lib/presentation/widgets/common/error_widget.dart
import 'package:flutter/material.dart';
import 'custom_button.dart';

enum ErrorType { general, network, notFound, server, empty }

class CustomErrorWidget extends StatelessWidget {
  final ErrorType type;
  final String? title;
  final String? message;
  final VoidCallback? onRetry;
  final String? retryText;
  final IconData? icon;
  final Color? color;

  const CustomErrorWidget({
    super.key,
    this.type = ErrorType.general,
    this.title,
    this.message,
    this.onRetry,
    this.retryText,
    this.icon,
    this.color,
  });

  const CustomErrorWidget.network({
    super.key,
    this.title,
    this.message,
    this.onRetry,
    this.retryText,
    this.color,
  }) : type = ErrorType.network, icon = null;

  const CustomErrorWidget.notFound({
    super.key,
    this.title,
    this.message,
    this.onRetry,
    this.retryText,
    this.color,
  }) : type = ErrorType.notFound, icon = null;

  const CustomErrorWidget.server({
    super.key,
    this.title,
    this.message,
    this.onRetry,
    this.retryText,
    this.color,
  }) : type = ErrorType.server, icon = null;

  const CustomErrorWidget.empty({
    super.key,
    this.title,
    this.message,
    this.onRetry,
    this.retryText,
    this.color,
  }) : type = ErrorType.empty, icon = null;

  @override
  Widget build(BuildContext context) {
    final errorConfig = _getErrorConfig();
    final errorColor = color ?? Colors.grey.shade600;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon ?? errorConfig.icon,
              size: 80,
              color: errorColor,
            ),
            const SizedBox(height: 24),
            Text(
              title ?? errorConfig.title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message ?? errorConfig.message,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 32),
              CustomButton.primary(
                text: retryText ?? 'Try Again',
                onPressed: onRetry,
                icon: Icons.refresh,
              ),
            ],
          ],
        ),
      ),
    );
  }

  _ErrorConfig _getErrorConfig() {
    switch (type) {
      case ErrorType.network:
        return _ErrorConfig(
          icon: Icons.wifi_off,
          title: 'No Internet Connection',
          message: 'Please check your internet connection and try again.',
        );
      case ErrorType.notFound:
        return _ErrorConfig(
          icon: Icons.search_off,
          title: 'Not Found',
          message: 'The content you\'re looking for could not be found.',
        );
      case ErrorType.server:
        return _ErrorConfig(
          icon: Icons.error_outline,
          title: 'Server Error',
          message: 'Something went wrong on our end. Please try again later.',
        );
      case ErrorType.empty:
        return _ErrorConfig(
          icon: Icons.inbox,
          title: 'Nothing Here',
          message: 'No data available at the moment.',
        );
      case ErrorType.general:
        return _ErrorConfig(
          icon: Icons.error_outline,
          title: 'Something Went Wrong',
          message: 'An unexpected error occurred. Please try again.',
        );
    }
  }
}

class _ErrorConfig {
  final IconData icon;
  final String title;
  final String message;

  _ErrorConfig({
    required this.icon,
    required this.title,
    required this.message,
  });
}

// Inline error widget for form fields
class InlineErrorWidget extends StatelessWidget {
  final String message;
  final IconData? icon;

  const InlineErrorWidget({
    super.key,
    required this.message,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(
            icon ?? Icons.error_outline,
            color: Colors.red.shade600,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Colors.red.shade600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Success message widget
class SuccessWidget extends StatelessWidget {
  final String message;
  final IconData? icon;

  const SuccessWidget({
    super.key,
    required this.message,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          Icon(
            icon ?? Icons.check_circle_outline,
            color: Colors.green.shade600,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Colors.green.shade600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}