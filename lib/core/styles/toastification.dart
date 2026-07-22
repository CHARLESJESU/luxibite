import 'package:flutter/material.dart';
import 'package:flutter_toast_notification/flutter_toast_notification.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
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

  static final _toast = FlutterToast();

  // ─────────────────────────────────────────────
  // Shared style constants
  // ─────────────────────────────────────────────
  static const double _borderRadius = 16.0;
  static const double _iconSize = 26.0;
  static const double _fontSize = 13.0;

  static EdgeInsets get _padding =>
      EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.6.h);

  /// Dynamic margin calculation to respect SafeArea and avoid status bar overlap.
  static EdgeInsets _getMargin(BuildContext context, ToastPosition position) {
    final double topPadding = MediaQuery.of(context).padding.top;
    if (position == ToastPosition.top) {
      // If topPadding is 0 (e.g. status bar hidden), use a sensible default like 5.h
      return EdgeInsets.only(
        top: topPadding > 0 ? topPadding + 1.h : 6.h,
        left: 4.w,
        right: 4.w,
        bottom: 1.h,
      );
    }
    return EdgeInsets.only(
      bottom: 4.h,
      left: 4.w,
      right: 4.w,
      top: 1.h,
    );
  }

  static List<BoxShadow> _shadow(Color color) => [
    BoxShadow(
      color: color.withOpacity(0.25),
      blurRadius: 20,
      spreadRadius: 0,
      offset: const Offset(0, 8),
    ),
  ];

  // ─────────────────────────────────────────────
  // ✅  SUCCESS
  // ─────────────────────────────────────────────
  static void success(
    BuildContext context,
    String message, {
    ToastPosition position = ToastPosition.top,
    Duration duration = const Duration(seconds: 3),
  }) {
    const successColor = Color(0xFF22C55E); // vivid green
    const bgColor = Color(0xFFF0FDF4);
    const textColor = Color(0xFF14532D);

    _toast.show(
      context,
      message,
      type: ToastType.success,
      styleType: ToastStyleType.flat,
      position: position,
      duration: duration,
      backgroundColor: bgColor,
      textColor: textColor,
      iconColor: successColor,
      iconSize: _iconSize,
      iconPosition: IconPosition.left,
      iconMargin: EdgeInsets.only(right: 3.w),
      fontSize: _fontSize,
      fontWeight: FontWeight.w600,
      borderRadius: _borderRadius,
      padding: _padding,
      margin: _getMargin(context, position),
      border: Border.all(color: successColor.withOpacity(0.4), width: 1.2),
      boxShadow: _shadow(successColor),
      crossAxisAlignment: CrossAxisAlignment.center,
    );
  }

  // ─────────────────────────────────────────────
  // ❌  FAILURE / ERROR
  // ─────────────────────────────────────────────
  static void failure(
    BuildContext context,
    String message, {
    ToastPosition position = ToastPosition.top,
    Duration duration = const Duration(seconds: 4),
  }) {
    const errorColor = Color(0xFFEF4444); // vivid red
    const bgColor = Color(0xFFFFF1F2);
    const textColor = Color(0xFF7F1D1D);

    _toast.show(
      context,
      message,
      type: ToastType.error,
      styleType: ToastStyleType.flat,
      position: position,
      duration: duration,
      backgroundColor: bgColor,
      textColor: textColor,
      iconColor: errorColor,
      iconSize: _iconSize,
      iconPosition: IconPosition.left,
      iconMargin: EdgeInsets.only(right: 3.w),
      fontSize: _fontSize,
      fontWeight: FontWeight.w600,
      borderRadius: _borderRadius,
      padding: _padding,
      margin: _getMargin(context, position),
      border: Border.all(color: errorColor.withOpacity(0.4), width: 1.2),
      boxShadow: _shadow(errorColor),
      crossAxisAlignment: CrossAxisAlignment.center,
    );
  }

  // ─────────────────────────────────────────────
  // 🌐  NETWORK ERROR
  // ─────────────────────────────────────────────
  static void networkError(
    BuildContext context, {
    String? message,
    ToastPosition position = ToastPosition.top,
    Duration duration = const Duration(seconds: 5),
  }) {
    final displayMessage =
        message ?? 'No internet connection. Please check your network.';
    const networkColor = Color(0xFFF59E0B); // amber
    const bgColor = Color(0xFFFFFBEB);
    const textColor = Color(0xFF78350F);

    _toast.show(
      context,
      displayMessage,
      type: ToastType.warning,
      styleType: ToastStyleType.flat,
      position: position,
      duration: duration,
      backgroundColor: bgColor,
      textColor: textColor,
      iconColor: networkColor,
      iconSize: _iconSize,
      iconPosition: IconPosition.left,
      iconMargin: EdgeInsets.only(right: 3.w),
      fontSize: _fontSize,
      fontWeight: FontWeight.w600,
      borderRadius: _borderRadius,
      padding: _padding,
      margin: _getMargin(context, position),
      border: Border.all(color: networkColor.withOpacity(0.45), width: 1.2),
      boxShadow: _shadow(networkColor),
      crossAxisAlignment: CrossAxisAlignment.center,
    );
  }

  // ─────────────────────────────────────────────
  // ℹ️  INFO  (bonus — useful for general notices)
  // ─────────────────────────────────────────────
  static void info(
    BuildContext context,
    String message, {
    ToastPosition position = ToastPosition.top,
    Duration duration = const Duration(seconds: 3),
  }) {
    // Uses the project's primary orange as the accent for "info"
    const infoColor = AppColors.primary;
    const bgColor = Color(0xFFFFF7ED);
    const textColor = Color(0xFF7C2D12);

    _toast.show(
      context,
      message,
      type: ToastType.info,
      styleType: ToastStyleType.flat,
      position: position,
      duration: duration,
      backgroundColor: bgColor,
      textColor: textColor,
      iconColor: infoColor,
      iconSize: _iconSize,
      iconPosition: IconPosition.left,
      iconMargin: EdgeInsets.only(right: 3.w),
      fontSize: _fontSize,
      fontWeight: FontWeight.w600,
      borderRadius: _borderRadius,
      padding: _padding,
      margin: _getMargin(context, position),
      border: Border.all(color: infoColor.withOpacity(0.4), width: 1.2),
      boxShadow: _shadow(infoColor),
      crossAxisAlignment: CrossAxisAlignment.center,
    );
  }
}
