import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/services/auth_service.dart';
import '../../core/styles/toastification.dart';
import 'widgets/index.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    final email = _emailController.text.trim();
    final l10n = AppLocalizations.of(context)!;

    if (email.isEmpty) {
      AppToast.failure(context, 'Please enter your email');
      return;
    }

    if (!email.contains('@')) {
      AppToast.failure(context, 'Please enter a valid email');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ref
          .read(authServiceProvider)
          .forgotPassword(email: email);

      if (response.statusCode == 200) {
        AppToast.success(context, l10n.forgotPasswordSuccess);
        context.push('/verify-otp', extra: email);
      }
    } catch (e) {
      AppToast.failure(context, 'Failed to send OTP. Please try again.');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header with integrated controls
              AuthGradientHeader(
                icon: Icons.lock_reset,
                title: l10n.forgotPasswordTitle,
                subtitle: l10n.forgotPasswordSubtitle,
              ),

              SizedBox(height: 4.h),

              // Form section
              AuthFormSection(
                spacing: 3.0,
                children: [
                  AuthInputField(
                    label: l10n.emailOrUsernameLabel,
                    hintText: l10n.emailOrUsernameHint,
                    prefixIcon: Icons.email_outlined,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    margin: EdgeInsets.zero,
                  ),
                  AuthPrimaryButton(
                    text: l10n.sendResetLink,
                    onPressed: _sendResetLink,
                    isLoading: _isLoading,
                    icon: Icons.send,
                    margin: EdgeInsets.zero,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
