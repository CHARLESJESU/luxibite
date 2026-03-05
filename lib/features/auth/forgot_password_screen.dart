import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/providers/locale_provider.dart';
import '../../core/styles/app_theme.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;
    final currentThemeMode = ref.watch(themeProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  // Top orange curve header — matching auth_screen.dart style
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
                              Icons.lock_reset,
                              color: AppColors.primary,
                              size: 10.w,
                            ),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          l10n.forgotPasswordTitle,
                          style: textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 1.5.h),
                        Text(
                          l10n.forgotPasswordSubtitle,
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 4.h),
                  // Email / Username field
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.emailOrUsernameLabel,
                          style: textTheme.labelLarge,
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
                            controller: _emailController,
                            style: textTheme.bodyLarge,
                            decoration: InputDecoration(
                              prefixIcon: Icon(
                                Icons.email_outlined,
                                color: theme.brightness == Brightness.dark
                                    ? Colors.white38
                                    : Colors.black38,
                              ),
                              hintText: l10n.emailOrUsernameHint,
                              hintStyle: const TextStyle(color: Colors.grey),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 2.h,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 3.h),
                        // Send Reset Link button
                        SizedBox(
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
                            onPressed: () {
                              // Handle reset link logic
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  l10n.sendResetLink,
                                  style: textTheme.headlineMedium?.copyWith(
                                    fontSize: 14.sp,
                                    color: AppColors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        // Back to login
                        Center(
                          child: TextButton(
                            onPressed: () => context.pop(),
                            child: Text(
                              l10n.backToLogin,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 3.h),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Controls (Theme & Language) — matching auth_screen.dart overlay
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
            // Back button overlaid on gradient
            Positioned(
              top: 1.h,
              left: 2.w,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () => context.pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
