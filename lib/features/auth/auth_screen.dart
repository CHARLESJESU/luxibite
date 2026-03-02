import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/providers/locale_provider.dart';
import '../../core/styles/app_theme.dart';
import 'auth_controller.dart';
import 'auth_state.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    await ref.read(authControllerProvider.notifier).login(email, password);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final currentThemeMode = ref.watch(themeProvider);
    final localizations = AppLocalizations.of(context)!;
    final authState = ref.watch(authControllerProvider);

    // Listen for auth state changes
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (next is AuthSuccess) {
        context.go('/home');
      } else if (next is AuthFailure) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.message)));
      }
    });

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
                          style: textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 1.5.h),
                        Text(
                          localizations.appSubtitle,
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white70,
                          ),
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
                                Icons.person_outline,
                                color: theme.brightness == Brightness.dark
                                    ? Colors.white38
                                    : Colors.black38,
                              ),
                              hintText: localizations.usernameHint,
                              hintStyle: const TextStyle(color: Colors.grey),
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
                        _PasswordField(controller: _passwordController),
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
                        onPressed: authState is AuthLoading
                            ? null
                            : _handleLogin,
                        child: authState is AuthLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    localizations.signIn,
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
                  ),
                  SizedBox(height: 2.h),
                  // Forgot Password
                  TextButton(
                    onPressed: () => context.push('/forgot-password'),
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
                        onTap: () => context.push('/signup'),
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
  final TextEditingController controller;
  const _PasswordField({required this.controller});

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
        border: Border.all(
          color: theme.brightness == Brightness.dark
              ? Colors.white12
              : Colors.black12,
        ),
      ),
      child: TextField(
        controller: widget.controller,
        obscureText: _obscure,
        style: textTheme.bodyLarge,
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.lock_outline,
            color: theme.brightness == Brightness.dark
                ? Colors.white38
                : Colors.black38,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _obscure ? Icons.visibility_off : Icons.visibility,
              color: theme.brightness == Brightness.dark
                  ? Colors.white38
                  : Colors.black38,
            ),
            onPressed: () {
              setState(() {
                _obscure = !_obscure;
              });
            },
          ),
          hintText: localizations.passwordHint,
          hintStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 2.h),
        ),
      ),
    );
  }
}
