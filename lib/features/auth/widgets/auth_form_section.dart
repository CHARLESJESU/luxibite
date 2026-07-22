import 'package:flutter/material.dart';
import 'package:myfutureapp/core/utils/responsive.dart';

class AuthFormSection extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets? padding;
  final double spacing;

  const AuthFormSection({
    super.key,
    required this.children,
    this.padding,
    this.spacing = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? EdgeInsets.symmetric(horizontal: 6.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) SizedBox(height: spacing.h),
          ],
        ],
      ),
    );
  }
}
