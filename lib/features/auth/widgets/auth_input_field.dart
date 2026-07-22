import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';

class AuthInputField extends StatefulWidget {
  final String label;
  final String hintText;
  final IconData prefixIcon;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final bool showCounter;
  final EdgeInsets? margin;
  final String? Function(String?)? validator;
  final AutovalidateMode autovalidateMode;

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
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
  });

  @override
  State<AuthInputField> createState() => _AuthInputFieldState();
}

class _AuthInputFieldState extends State<AuthInputField> {
  final _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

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
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _isFocused
                    ? AppColors.primary
                    : (isDark ? Colors.white12 : AppColors.borderLight),
                width: _isFocused ? 1.6 : 1,
              ),
              boxShadow: _isFocused
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: TextFormField(
              controller: widget.controller,
              focusNode: _focusNode,
              style: textTheme.bodyLarge?.copyWith(fontSize: 13.5.sp),
              keyboardType: widget.keyboardType,
              inputFormatters: widget.inputFormatters,
              maxLength: widget.maxLength,
              validator: widget.validator,
              autovalidateMode: widget.autovalidateMode,
              decoration: InputDecoration(
                prefixIcon: Icon(
                  widget.prefixIcon,
                  color: _isFocused
                      ? AppColors.primary
                      : (isDark ? Colors.white38 : Colors.black38),
                ),
                hintText: widget.hintText,
                hintStyle: TextStyle(color: Colors.grey, fontSize: 13.sp),
                border: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                counterText: widget.showCounter ? null : '',
                contentPadding: EdgeInsets.symmetric(vertical: 2.h),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
