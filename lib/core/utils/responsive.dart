import 'package:flutter/material.dart';

/// MediaQuery-based replacement for the `sizer` package.
/// Wrap the app root with [ResponsiveInit]; then use `.w`, `.h`, `.sp`
/// on any num anywhere in the tree, same as sizer did.
class ResponsiveInit extends StatelessWidget {
  final Widget child;
  const ResponsiveInit({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        final size = MediaQuery.of(context).size;
        _Responsive.screenWidth = size.width;
        _Responsive.screenHeight = size.height;
        return child;
      },
    );
  }
}

class _Responsive {
  static double screenWidth = 360;
  static double screenHeight = 690;
}

extension ResponsiveNum on num {
  /// percent of screen width
  double get w => this * _Responsive.screenWidth / 100;

  /// percent of screen height
  double get h => this * _Responsive.screenHeight / 100;

  /// font size scaled to screen width (sizer used diagonal; width is close
  /// enough and matches most phone aspect ratios)
  // ponytail: width-based scale, not diagonal — revisit if tablets look off
  double get sp => this * _Responsive.screenWidth / 360;
}
