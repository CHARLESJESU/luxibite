import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/styles/app_theme.dart';

class AuthGradientHeader extends ConsumerWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final double height;
  final bool showBackButton;
  final bool showThemeControls;
  final VoidCallback? onBackPressed;

  const AuthGradientHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.height = 35,
    this.showBackButton = true,
    this.showThemeControls = true,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final currentThemeMode = ref.watch(themeProvider);

    return Container(
      width: double.infinity,
      height: height.h,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.elliptical(300, 80),
          bottomRight: Radius.elliptical(300, 80),
        ),
      ),
      child: Stack(
        children: [
          // Main content - properly centered
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 18.w,
                  height: 18.w,
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Center(
                    child: Image.asset(
                      currentThemeMode == ThemeMode.dark
                          ? 'assets/logos/appdarkicon-removebg-preview.png'
                          : 'assets/logos/appicon-removebg-preview.png',
                      width: 11.w,
                      height: 11.w,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(icon, color: AppColors.primary, size: 10.w),
                    ),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  title,
                  style: textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 1.5.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 13.5.sp,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Back button
          if (showBackButton)
            Positioned(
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
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 18,
                  ),
                  onPressed: onBackPressed ?? () => context.pop(),
                ),
              ),
            ),

          // Theme and language controls
          if (showThemeControls)
            Positioned(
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
                    padding: EdgeInsets.symmetric(
                      horizontal: 2.w,
                      vertical: 1.h,
                    ),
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
