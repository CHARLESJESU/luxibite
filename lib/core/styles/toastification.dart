import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:toastification/toastification.dart';
import '../constants/app_colors.dart';

/// Centralised toast helper for the app.
///
/// Usage:
/// ```dart
/// AppToast.success(context, 'Profile saved!');
/// AppToast.failure(context, 'Invalid credentials.');
/// AppToast.networkError(context);
/// AppToast.networkError(context, message: 'No internet. Please try again.');
/// ```
abstract class AppToast {
  AppToast._();

  // ─────────────────────────────────────────────
  // Shared style constants
  // ─────────────────────────────────────────────
  static const double _borderRadius = 16.0;
  static const double _iconSize = 26.0;
  static const double _fontSize = 13.0;

  static EdgeInsets get _padding =>
      EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.6.h);

  static EdgeInsets _marginForAlignment(
    BuildContext context,
    Alignment alignment,
  ) {
    final safeTop = MediaQuery.paddingOf(context).top;
    final topOffset = safeTop;

    if (alignment == Alignment.topCenter) {
      return EdgeInsets.fromLTRB(4.w, topOffset, 4.w, 0.8.h);
    }

    if (alignment == Alignment.topLeft) {
      return EdgeInsets.fromLTRB(2.8.w, topOffset, 4.w, 0.8.h);
    }

    if (alignment == Alignment.topRight) {
      return EdgeInsets.fromLTRB(4.w, topOffset, 2.8.w, 0.8.h);
    }

    if (alignment == Alignment.bottomCenter) {
      return EdgeInsets.fromLTRB(4.w, 0.8.h, 4.w, 1.h);
    }

    if (alignment == Alignment.bottomLeft) {
      return EdgeInsets.fromLTRB(2.8.w, 0.8.h, 4.w, 1.h);
    }

    if (alignment == Alignment.bottomRight) {
      return EdgeInsets.fromLTRB(4.w, 0.8.h, 2.8.w, 1.h);
    }

    return EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h);
  }

  static List<BoxShadow> _shadow(Color color) => [
    BoxShadow(
      color: color.withOpacity(0.25),
      blurRadius: 20,
      spreadRadius: 0,
      offset: const Offset(0, 8),
    ),
  ];

  static void _show(
    BuildContext context,
    String message, {
    required ToastificationType type,
    required Color accentColor,
    required Color backgroundColor,
    required Color textColor,
    required IconData icon,
    Alignment alignment = Alignment.topRight,
    Duration duration = const Duration(seconds: 3),
  }) {
    toastification.showCustom(
      context: context,
      alignment: alignment,
      autoCloseDuration: duration,
      dismissDirection: DismissDirection.horizontal,
      builder: (context, item) {
        return Material(
          color: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.9,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            margin: _marginForAlignment(context, alignment),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(_borderRadius),
              border: Border.all(
                color: accentColor.withOpacity(0.4),
                width: 1.2,
              ),
              boxShadow: _shadow(accentColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(icon, color: accentColor, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: _fontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => toastification.dismissById(item.id),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      Icons.close,
                      size: 16,
                      color: textColor.withOpacity(0.75),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────────
  // ✅  SUCCESS
  // ─────────────────────────────────────────────
  static void success(
    BuildContext context,
    String message, {
    Alignment alignment = Alignment.topRight,
    Duration duration = const Duration(seconds: 3),
  }) {
    const successColor = Color(0xFF22C55E); // vivid green
    const bgColor = Color(0xFFF0FDF4);
    const textColor = Color(0xFF14532D);

    _show(
      context,
      message,
      type: ToastificationType.success,
      accentColor: successColor,
      backgroundColor: bgColor,
      textColor: textColor,
      icon: Icons.check_circle_outline,
      alignment: alignment,
      duration: duration,
    );
  }

  // ─────────────────────────────────────────────
  // ❌  FAILURE / ERROR
  // ─────────────────────────────────────────────
  static void failure(
    BuildContext context,
    String message, {
    Alignment alignment = Alignment.topRight,
    Duration duration = const Duration(seconds: 4),
  }) {
    const errorColor = Color(0xFFEF4444); // vivid red
    const bgColor = Color(0xFFFFF1F2);
    const textColor = Color(0xFF7F1D1D);

    _show(
      context,
      message,
      type: ToastificationType.error,
      accentColor: errorColor,
      backgroundColor: bgColor,
      textColor: textColor,
      icon: Icons.error_outline,
      alignment: alignment,
      duration: duration,
    );
  }

  // ─────────────────────────────────────────────
  // 🌐  NETWORK ERROR
  // ─────────────────────────────────────────────
  static void networkError(
    BuildContext context, {
    String? message,
    Alignment alignment = Alignment.topRight,
    Duration duration = const Duration(seconds: 5),
  }) {
    final displayMessage =
        message ?? 'No internet connection. Please check your network.';
    const networkColor = Color(0xFFF59E0B); // amber
    const bgColor = Color(0xFFFFFBEB);
    const textColor = Color(0xFF78350F);

    _show(
      context,
      displayMessage,
      type: ToastificationType.warning,
      accentColor: networkColor,
      backgroundColor: bgColor,
      textColor: textColor,
      icon: Icons.wifi_off_rounded,
      alignment: alignment,
      duration: duration,
    );
  }

  // ─────────────────────────────────────────────
  // ℹ️  INFO  (bonus — useful for general notices)
  // ─────────────────────────────────────────────
  static void info(
    BuildContext context,
    String message, {
    Alignment alignment = Alignment.topRight,
    Duration duration = const Duration(seconds: 3),
  }) {
    // Uses the project's primary orange as the accent for "info"
    const infoColor = AppColors.primary;
    const bgColor = Color(0xFFFFF7ED);
    const textColor = Color(0xFF7C2D12);

    _show(
      context,
      message,
      type: ToastificationType.info,
      accentColor: infoColor,
      backgroundColor: bgColor,
      textColor: textColor,
      icon: Icons.info_outline,
      alignment: alignment,
      duration: duration,
    );
  }
}
