import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/services/auth_service.dart';
import '../../core/styles/toastification.dart';
import 'widgets/index.dart';

class VerifyOtpScreen extends ConsumerStatefulWidget {
  final String email;

  const VerifyOtpScreen({Key? key, required this.email}) : super(key: key);

  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  final _otpController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();
    final l10n = AppLocalizations.of(context)!;

    if (otp.isEmpty) {
      AppToast.failure(context, 'Please enter OTP');
      return;
    }

    if (otp.length != 6) {
      AppToast.failure(context, 'Please enter valid 6-digit OTP');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ref
          .read(authServiceProvider)
          .verifyOtp(email: widget.email, otp: otp);

      if (response.statusCode == 200) {
        AppToast.success(context, l10n.otpVerificationSuccess);
        context.pushReplacement('/reset-password', extra: widget.email);
      }
    } catch (e) {
      AppToast.failure(context, 'Invalid OTP. Please try again.');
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
                icon: Icons.verified_user,
                title: l10n.verifyOtpTitle,
                subtitle: l10n.verifyOtpSubtitle,
              ),

              SizedBox(height: 4.h),

              // Form section
              AuthFormSection(
                spacing: 3.0,
                children: [
                  AuthInputField(
                    label: l10n.otpLabel,
                    hintText: l10n.otpHint,
                    prefixIcon: Icons.security,
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    maxLength: 6,
                    margin: EdgeInsets.zero,
                  ),
                  AuthPrimaryButton(
                    text: l10n.verifyOtp,
                    onPressed: _verifyOtp,
                    isLoading: _isLoading,
                    icon: Icons.verified_user,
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
