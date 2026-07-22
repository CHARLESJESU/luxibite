import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/styles/toastification.dart';
import 'auth_controller.dart';
import 'auth_state.dart';
import '../userside/profile/restaurant_select_screen.dart';
import 'widgets/index.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _autovalidate = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    setState(() => _autovalidate = true);
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    await ref.read(authControllerProvider.notifier).login(email, password);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final authState = ref.watch(authControllerProvider);

    // Listen for auth state changes
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (next is AuthSuccess) {
        AppToast.success(context, localizations.loginSuccessMessage);

        // Inspect response data
        final data = next.data;
        bool isRestaurantOwner = false;
        String? linked;
        String userCode = '';
        try {
          if (data is Map) {
            final resp = data['responseData'] ?? data;
            if (resp is Map) {
              isRestaurantOwner =
                  resp['isrestaurentowner'] == true ||
                  resp['isRestaurentOwner'] == true;
              linked =
                  (resp['linkedrestaurantcode'] ?? resp['linkedRestaurantCode'])
                      ?.toString();
              userCode =
                  (resp['usercode'] ?? resp['userCode'])?.toString() ?? '';
            }
          }
        } catch (_) {
          linked = null;
        }

        final hasLinked =
            linked != null &&
            linked.isNotEmpty &&
            linked != '0' &&
            linked.toLowerCase() != 'null';

        if (isRestaurantOwner) {
          if (hasLinked) {
            context.go('/admin');
          } else {
            context.go('/admin-restaurant-select', extra: userCode);
          }
          return;
        }

        if (hasLinked) {
          context.go('/home');
        } else {
          // Navigate to restaurant selection so user links a restaurant
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const RestaurantSelectScreen()),
          );
        }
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
              ).animate().fadeIn(duration: 350.ms),

              SizedBox(height: 4.h),

              // Form section
              Form(
                key: _formKey,
                child: AuthFormSection(
                  spacing: 2.0,
                  children: [
                    AuthInputField(
                      label: localizations.usernameLabel,
                      hintText: localizations.usernameHint,
                      prefixIcon: Icons.person_outline,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      margin: EdgeInsets.zero,
                      autovalidateMode: _autovalidate
                          ? AutovalidateMode.onUserInteraction
                          : AutovalidateMode.disabled,
                      validator: (value) {
                        final v = value?.trim() ?? '';
                        if (v.isEmpty) return 'Email is required';
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),
                    AuthPasswordField(
                      label: localizations.passwordLabel,
                      hintText: localizations.passwordHint,
                      controller: _passwordController,
                      margin: EdgeInsets.zero,
                      autovalidateMode: _autovalidate
                          ? AutovalidateMode.onUserInteraction
                          : AutovalidateMode.disabled,
                      validator: (value) {
                        if ((value ?? '').isEmpty) return 'Password is required';
                        return null;
                      },
                    ),
                    AuthPrimaryButton(
                      text: localizations.signIn,
                      onPressed: authState is AuthLoading ? null : _handleLogin,
                      isLoading: authState is AuthLoading,
                      margin: EdgeInsets.zero,
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 100.ms, duration: 350.ms).slideY(
                    begin: 0.08,
                    end: 0,
                    curve: Curves.easeOut,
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
              SizedBox(height: 3.h),
            ],
          ),
        ),
      ),
    );
  }
}
