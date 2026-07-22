import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Full-page loading animation shown instead of a bare spinner.
class AppLoader extends StatelessWidget {
  final double size;

  const AppLoader({super.key, this.size = 160});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Lottie.asset(
        'assets/animations/preparing_food.json',
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }
}
