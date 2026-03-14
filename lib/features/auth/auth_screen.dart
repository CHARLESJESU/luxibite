import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/services/storage_service.dart';
import '../../core/styles/toastification.dart';
import 'auth_controller.dart';
import 'auth_state.dart';
import 'widgets/index.dart';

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
      AppToast.failure(context, 'Please enter email and password');
      return;
    }

    await ref.read(authControllerProvider.notifier).login(email, password);
  }

  Future<void> _navigateAfterLogin() async {
    final storageService = ref.read(storageServiceProvider);
    final isRestaurantOwner = await storageService
        .isStoredUserRestaurantOwner();

    if (!mounted) return;
    context.go(isRestaurantOwner ? '/adminbottomnav' : '/bottomnav');
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final authState = ref.watch(authControllerProvider);

    // Listen for auth state changes
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (next is AuthSuccess) {
        AppToast.success(context, localizations.loginSuccessMessage);
        _navigateAfterLogin();
      } else if (next is AuthFailure) {
        AppToast.failure(context, next.message);
      }
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header with integrated controls (no back button for main auth)
              AuthGradientHeader(
                icon: Icons.restaurant_menu,
                title: localizations.appTitle,
                subtitle: localizations.appSubtitle,
                showBackButton: false,
              ),

              SizedBox(height: 4.h),

              // Form section
              AuthFormSection(
                spacing: 2.0,
                children: [
                  AuthInputField(
                    label: localizations.usernameLabel,
                    hintText: localizations.usernameHint,
                    prefixIcon: Icons.person_outline,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    margin: EdgeInsets.zero,
                  ),
                  AuthPasswordField(
                    label: localizations.passwordLabel,
                    hintText: localizations.passwordHint,
                    controller: _passwordController,
                    margin: EdgeInsets.zero,
                  ),
                  AuthPrimaryButton(
                    text: localizations.signIn,
                    onPressed: authState is AuthLoading ? null : _handleLogin,
                    isLoading: authState is AuthLoading,
                    margin: EdgeInsets.zero,
                  ),
                ],
              ),

              SizedBox(height: 2.h),

              // Forgot Password
              TextButton(
                onPressed: () => context.push('/forgot-password'),
                child: Text(
                  localizations.forgotPassword,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 13.5.sp,
                    color: Theme.of(context).colorScheme.secondary,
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
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(fontSize: 13.sp),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/signup'),
                    child: Text(
                      localizations.signUp,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13.5.sp,
                        color: Theme.of(context).colorScheme.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Don\'t have an admin account?',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(fontSize: 13.sp),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/admin-signup'),
                    child: Text(
                      localizations.signUp,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13.5.sp,
                        color: Theme.of(context).colorScheme.secondary,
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
      ),
    );
  }
}
