import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

class AuthInputField extends StatelessWidget {
  final String label;
  final String hintText;
  final IconData prefixIcon;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final bool showCounter;
  final EdgeInsets? margin;

  const AuthInputField({
    super.key,
    required this.label,
    required this.hintText,
    required this.prefixIcon,
    this.controller,
    this.keyboardType,
    this.inputFormatters,
    this.maxLength,
    this.showCounter = false,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Padding(
      padding: margin ?? EdgeInsets.symmetric(horizontal: 6.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.labelLarge?.copyWith(fontSize: 13.5.sp)),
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
              controller: controller,
              style: textTheme.bodyLarge?.copyWith(fontSize: 13.5.sp),
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              maxLength: maxLength,
              decoration: InputDecoration(
                prefixIcon: Icon(
                  prefixIcon,
                  color: theme.brightness == Brightness.dark
                      ? Colors.white38
                      : Colors.black38,
                ),
                hintText: hintText,
                hintStyle: TextStyle(color: Colors.grey, fontSize: 13.sp),
                border: InputBorder.none,
                counterText: showCounter ? null : '',
                contentPadding: EdgeInsets.symmetric(vertical: 2.h),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
