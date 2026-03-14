import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class AuthPasswordField extends StatefulWidget {
  final String label;
  final String hintText;
  final TextEditingController? controller;
  final EdgeInsets? margin;

  const AuthPasswordField({
    super.key,
    required this.label,
    required this.hintText,
    this.controller,
    this.margin,
  });

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Padding(
      padding: widget.margin ?? EdgeInsets.symmetric(horizontal: 6.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: textTheme.labelLarge?.copyWith(fontSize: 13.5.sp),
          ),
          SizedBox(height: 1.h),
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.brightness == Brightness.dark
                    ? Colors.white12
                    : Colors.black12,
              ),
            ),
            child: TextField(
              controller: widget.controller,
              style: textTheme.bodyLarge?.copyWith(fontSize: 13.5.sp),
              obscureText: !_isPasswordVisible,
              decoration: InputDecoration(
                prefixIcon: Icon(
                  Icons.lock_outline,
                  color: theme.brightness == Brightness.dark
                      ? Colors.white38
                      : Colors.black38,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: theme.brightness == Brightness.dark
                        ? Colors.white38
                        : Colors.black38,
                  ),
                  onPressed: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                ),
                hintText: widget.hintText,
                hintStyle: TextStyle(color: Colors.grey, fontSize: 13.sp),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 2.h),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
