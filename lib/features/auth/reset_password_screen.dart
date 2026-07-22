import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/services/auth_service.dart';
import '../../core/styles/toastification.dart';
import 'widgets/index.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  final String email;

  const ResetPasswordScreen({Key? key, required this.email}) : super(key: key);

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    final l10n = AppLocalizations.of(context)!;

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      AppToast.failure(context, 'Please fill all fields');
      return;
    }

    if (newPassword != confirmPassword) {
      AppToast.failure(context, l10n.passwordsDoNotMatch);
      return;
    }

    if (newPassword.length < 6) {
      AppToast.failure(context, 'Password must be at least 6 characters');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ref
          .read(authServiceProvider)
          .resetPassword(email: widget.email, newPassword: newPassword);

      if (response.statusCode == 200) {
        AppToast.success(context, l10n.passwordResetSuccess);
        context.go('/auth');
      }
    } catch (e) {
      AppToast.failure(context, 'Failed to reset password. Please try again.');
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
                title: l10n.resetPasswordTitle,
                subtitle: l10n.resetPasswordSubtitle,
              ),

              SizedBox(height: 4.h),

              // Form section
              AuthFormSection(
                spacing: 2.0,
                children: [
                  AuthPasswordField(
                    label: l10n.newPasswordLabel,
                    hintText: l10n.newPasswordHint,
                    controller: _newPasswordController,
                    margin: EdgeInsets.zero,
                  ),
                  AuthPasswordField(
                    label: l10n.confirmNewPasswordLabel,
                    hintText: l10n.confirmNewPasswordHint,
                    controller: _confirmPasswordController,
                    margin: EdgeInsets.zero,
                  ),
                  AuthPrimaryButton(
                    text: l10n.resetPassword,
                    onPressed: _resetPassword,
                    isLoading: _isLoading,
                    icon: Icons.check_circle,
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
