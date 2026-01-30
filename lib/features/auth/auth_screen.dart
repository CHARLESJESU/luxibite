import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/styles/app_theme.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/providers/locale_provider.dart';

class AuthScreen extends ConsumerWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final currentThemeMode = ref.watch(themeProvider);
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  // Top orange curve and logo
                  Container(
                    width: double.infinity,
                    height: 35.h,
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
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: 3.h),
                        Container(
                          width: 18.w,
                          height: 18.w,
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.restaurant_menu,
                              color: AppColors.primary,
                              size: 10.w,
                            ),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          localizations.appTitle,
                          style: textTheme.headlineMedium,
                        ),
                        SizedBox(height: 1.5.h),
                        Text(
                          localizations.appSubtitle,
                          style: textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 4.h),
                  // Username field
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localizations.usernameLabel,
                          style: textTheme.labelLarge,
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextField(
                            style: textTheme.bodyLarge,
                            decoration: InputDecoration(
                              prefixIcon: Icon(
                                Icons.person,
                                color: textTheme.bodyMedium?.color,
                              ),
                              hintText: localizations.usernameHint,
                              hintStyle: textTheme.bodyMedium,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 2.h,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 2.h),
                  // Password field
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localizations.passwordLabel,
                          style: textTheme.labelLarge,
                        ),
                        SizedBox(height: 1.h),
                        _PasswordField(),
                      ],
                    ),
                  ),
                  SizedBox(height: 3.h),
                  // Sign In button
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                    child: SizedBox(
                      width: double.infinity,
                      height: 7.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                          elevation: 8,
                          shadowColor: AppColors.primary.withOpacity(0.3),
                        ),
                        onPressed: () {},
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              localizations.signIn,
                              style: textTheme.headlineMedium?.copyWith(
                                fontSize: 14.sp,
                                color: AppColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  // Forgot Password
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      localizations.forgotPassword,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 1.h),
                  // Sign Up
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        localizations.noAccount,
                        style: textTheme.bodyMedium,
                      ),
                      GestureDetector(
                        onTap: () {},
                        child: Text(
                          localizations.signUp,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                ],
              ),
            ),
            // Controls (Theme & Language)
            Positioned(
              top: 2.h,
              right: 4.w,
              child: Row(
                children: [
                  // Language Switcher
                  PopupMenuButton<Locale>(
                    icon: const Icon(Icons.language, color: Colors.white),
                    tooltip: 'Change Language',
                    onSelected: (Locale locale) {
                      ref.read(localeProvider.notifier).setLocale(locale);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: Locale('en'),
                        child: Text('English'),
                      ),
                      const PopupMenuItem(
                        value: Locale('hi'),
                        child: Text('Hindi (हिंदी)'),
                      ),
                      const PopupMenuItem(
                        value: Locale('ta'),
                        child: Text('Tamil (தமிழ்)'),
                      ),
                    ],
                  ),
                  SizedBox(width: 2.w),
                  // Theme Switcher
                  IconButton(
                    onPressed: () {
                      ref.read(themeProvider.notifier).toggleTheme();
                    },
                    icon: Icon(
                      currentThemeMode == ThemeMode.dark
                          ? Icons.light_mode
                          : Icons.dark_mode,
                      color: Colors.white,
                    ),
                    tooltip: 'Switch Theme',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordField extends ConsumerStatefulWidget {
  @override
  ConsumerState<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends ConsumerState<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final localizations = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        obscureText: _obscure,
        style: textTheme.bodyLarge,
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.lock, color: textTheme.bodyMedium?.color),
          suffixIcon: IconButton(
            icon: Icon(
              _obscure ? Icons.visibility_off : Icons.visibility,
              color: textTheme.bodyMedium?.color,
            ),
            onPressed: () {
              setState(() {
                _obscure = !_obscure;
              });
            },
          ),
          hintText: localizations.passwordHint,
          hintStyle: textTheme.bodyMedium,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 2.h),
        ),
      ),
    );
  }
}
