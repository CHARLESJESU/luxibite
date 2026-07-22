import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myfutureapp/core/utils/responsive.dart';

class AuthBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData? icon;

  const AuthBackButton({super.key, this.onPressed, this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Positioned(
      top: 4.h,
      left: 4.w,
      child: Container(
        width: 9.w,
        height: 9.w,
        decoration: BoxDecoration(
          color: theme.cardColor.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: Icon(icon ?? Icons.arrow_back, color: Colors.white, size: 18),
          onPressed: onPressed ?? () => context.pop(),
        ),
      ),
    );
  }
}
