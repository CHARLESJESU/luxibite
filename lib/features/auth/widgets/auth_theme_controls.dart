import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/styles/app_theme.dart';

class AuthThemeControls extends ConsumerWidget {
  const AuthThemeControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currentThemeMode = ref.watch(themeProvider);

    return Positioned(
      top: 4.h,
      right: 4.w,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Theme toggle
          Container(
            width: 9.w,
            height: 9.w,
            decoration: BoxDecoration(
              color: theme.cardColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(
                currentThemeMode == ThemeMode.dark
                    ? Icons.light_mode
                    : Icons.dark_mode,
                color: Colors.white,
                size: 18,
              ),
              onPressed: () {
                ref.read(themeProvider.notifier).toggleTheme();
              },
            ),
          ),
          SizedBox(width: 2.w),
          // Language toggle
          Container(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
            decoration: BoxDecoration(
              color: theme.cardColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _LanguageButton(
                  'EN',
                  'en',
                  ref.watch(localeProvider)?.languageCode == 'en',
                  ref,
                ),
                SizedBox(width: 1.w),
                _LanguageButton(
                  'हि',
                  'hi',
                  ref.watch(localeProvider)?.languageCode == 'hi',
                  ref,
                ),
                SizedBox(width: 1.w),
                _LanguageButton(
                  'த',
                  'ta',
                  ref.watch(localeProvider)?.languageCode == 'ta',
                  ref,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  final String text;
  final String languageCode;
  final bool isSelected;
  final WidgetRef ref;

  const _LanguageButton(
    this.text,
    this.languageCode,
    this.isSelected,
    this.ref,
  );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ref.read(localeProvider.notifier).setLocale(Locale(languageCode));
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: Colors.white,
            fontSize: 10.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
