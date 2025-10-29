import 'package:flutter/material.dart';

/// Variants for the button style
enum ButtonVariant {
  filled,
  outlined,
  text,
}

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double height;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = ButtonVariant.filled,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height = 56,
  });

  /// Primary (filled) button
  static Widget primary({
    Key? key,
    required String text,
    VoidCallback? onPressed,
    bool isLoading = false,
    IconData? icon,
    double? width,
    double height = 56,
  }) {
    return CustomButton(
      key: key,
      text: text,
      onPressed: onPressed,
      variant: ButtonVariant.filled,
      isLoading: isLoading || onPressed == null,
      icon: icon,
      width: width,
      height: height,
    );
  }

  /// Outlined button
  static Widget outlined({
    Key? key,
    required String text,
    VoidCallback? onPressed,
    bool isLoading = false,
    IconData? icon,
    double? width,
    double height = 56,
  }) {
    return CustomButton(
      key: key,
      text: text,
      onPressed: onPressed,
      variant: ButtonVariant.outlined,
      isLoading: isLoading || onPressed == null,
      icon: icon,
      width: width,
      height: height,
    );
  }

  /// Text button — RENAMED to avoid conflict with instance field 'text'
  static Widget textButton({
    Key? key,
    required String text,
    VoidCallback? onPressed,
    bool isLoading = false,
    IconData? icon,
    double? width,
    double height = 56,
  }) {
    return CustomButton(
      key: key,
      text: text,
      onPressed: onPressed,
      variant: ButtonVariant.text,
      isLoading: isLoading || onPressed == null,
      icon: icon,
      width: width,
      height: height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isEnabled = onPressed != null && !isLoading;

    Widget buttonChild = isLoading
        ? _buildLoadingIndicator(theme)
        : _buildButtonContent(theme);

    return switch (variant) {
      ButtonVariant.filled => _buildFilledButton(context, theme, buttonChild, isEnabled),
      ButtonVariant.outlined => _buildOutlinedButton(context, theme, buttonChild, isEnabled),
      ButtonVariant.text => _buildTextButton(context, theme, buttonChild, isEnabled),
    };
  }

  Widget _buildFilledButton(
    BuildContext context,
    ThemeData theme,
    Widget child,
    bool isEnabled,
  ) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? theme.primaryColor,
          foregroundColor: textColor ?? Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
          padding: EdgeInsets.zero,
        ),
        child: child,
      ),
    );
  }

  Widget _buildOutlinedButton(
    BuildContext context,
    ThemeData theme,
    Widget child,
    bool isEnabled,
  ) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: OutlinedButton(
        onPressed: isEnabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor ?? theme.primaryColor,
          side: BorderSide(color: backgroundColor ?? theme.primaryColor, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: EdgeInsets.zero,
        ),
        child: child,
      ),
    );
  }

  Widget _buildTextButton(
    BuildContext context,
    ThemeData theme,
    Widget child,
    bool isEnabled,
  ) {
    return SizedBox(
      width: width,
      height: height,
      child: TextButton(
        onPressed: isEnabled ? onPressed : null,
        style: TextButton.styleFrom(
          foregroundColor: textColor ?? theme.primaryColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: child,
      ),
    );
  }

  Widget _buildLoadingIndicator(ThemeData theme) {
    final Color color = variant == ButtonVariant.filled ? Colors.white : theme.primaryColor;
    return SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(color)),
    );
  }

  Widget _buildButtonContent(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: variant == ButtonVariant.text ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20),
          const SizedBox(width: 8),
        ],
        Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: variant == ButtonVariant.filled
                ? (textColor ?? Colors.white)
                : (textColor ?? theme.primaryColor),
          ),
        ),
      ],
    );
  }
}