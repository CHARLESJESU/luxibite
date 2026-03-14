import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/styles/toastification.dart';
import 'auth_controller.dart';
import 'auth_state.dart';
import 'widgets/index.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _fullNameController = TextEditingController();
  final _contactController = TextEditingController();
  final _addressController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _passwordsMatch = true;
  double _passwordStrength = 0;
  String _strengthText = '';
  Color _strengthColor = Colors.grey;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_updatePasswordStrength);
    _confirmPasswordController.addListener(_checkPasswords);
  }

  void _updatePasswordStrength() {
    final password = _passwordController.text;
    setState(() {
      if (password.isEmpty) {
        _passwordStrength = 0;
        _strengthText = '';
        _strengthColor = Colors.grey;
      } else if (password.length < 6) {
        _passwordStrength = 0.3;
        _strengthText = 'Weak';
        _strengthColor = Colors.red;
      } else if (password.length < 10) {
        _passwordStrength = 0.6;
        _strengthText = 'Medium';
        _strengthColor = Colors.orange;
      } else {
        _passwordStrength = 1.0;
        _strengthText = 'Strong';
        _strengthColor = Colors.green;
      }
      _checkPasswords();
    });
  }

  void _checkPasswords() {
    setState(() {
      _passwordsMatch =
          _passwordController.text == _confirmPasswordController.text;
    });
  }

  void _handleSignUp() async {
    if (!_passwordsMatch || _passwordController.text.isEmpty) {
      AppToast.failure(context, 'Passwords do not match or are empty');
      return;
    }

    final data = {
      "username": _fullNameController.text.trim(),
      "useremail": _usernameController.text.trim(),
      "phoneNumber": _contactController.text.trim(),
      "address": {
        "buildingNameandstreet": _addressController.text.trim(),
        "area": "",
        "city": "",
        "state": "",
        "country": "",
        "pincode": "",
      },
      "userpassword": _passwordController.text.trim(),
    };

    await ref.read(authControllerProvider.notifier).signup(data);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _contactController.dispose();
    _addressController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authControllerProvider);

    // Listen for auth state changes
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (next is AuthSuccess) {
        AppToast.success(context, 'Verification successful! Account created.');
        context.go('/auth'); // Go back to login
      } else if (next is AuthFailure) {
        AppToast.failure(context, next.message);
      }
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header with integrated controls
              AuthGradientHeader(
                icon: Icons.person_add,
                title: l10n.signUpTitle,
                subtitle: l10n.signUpSubtitle,
              ),

              SizedBox(height: 4.h),

              // Form section
              AuthFormSection(
                spacing: 2.0,
                children: [
                  AuthInputField(
                    label: l10n.fullNameLabel,
                    hintText: l10n.fullNameHint,
                    prefixIcon: Icons.person_outline,
                    controller: _fullNameController,
                    margin: EdgeInsets.zero,
                  ),
                  AuthInputField(
                    label: l10n.contactNumberLabel,
                    hintText: l10n.contactNumberHint,
                    prefixIcon: Icons.phone_outlined,
                    controller: _contactController,
                    keyboardType: TextInputType.phone,
                    margin: EdgeInsets.zero,
                  ),
                  AuthInputField(
                    label: l10n.addressLabel,
                    hintText: l10n.addressHint,
                    prefixIcon: Icons.location_on_outlined,
                    controller: _addressController,
                    margin: EdgeInsets.zero,
                  ),
                  AuthInputField(
                    label: l10n.usernameLabel,
                    hintText: l10n.usernameHint,
                    prefixIcon: Icons.alternate_email,
                    controller: _usernameController,
                    keyboardType: TextInputType.emailAddress,
                    margin: EdgeInsets.zero,
                  ),
                  // Custom password field with strength indicator
                  _buildPasswordFieldWithStrength(),
                  // Confirm password field
                  _buildConfirmPasswordField(),
                  AuthPrimaryButton(
                    text: l10n.signUp,
                    onPressed: authState is AuthLoading ? null : _handleSignUp,
                    isLoading: authState is AuthLoading,
                    icon: Icons.person_add,
                    margin: EdgeInsets.zero,
                  ),
                ],
              ),

              SizedBox(height: 2.h),

              // Already have account row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.alreadyHaveAccount ?? '',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(fontSize: 13.sp),
                  ),
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Text(
                      l10n.login ?? '',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13.5.sp,
                        color: Theme.of(context).colorScheme.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 4.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordFieldWithStrength() {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthPasswordField(
          label: l10n.createPasswordLabel,
          hintText: '••••••••',
          controller: _passwordController,
          margin: EdgeInsets.zero,
        ),
        if (_passwordController.text.isNotEmpty) ...[
          SizedBox(height: 1.h),
          _buildPasswordStrengthIndicator(
            _passwordStrength,
            _strengthText,
            _strengthColor,
          ),
        ],
      ],
    );
  }

  Widget _buildConfirmPasswordField() {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthPasswordField(
          label: l10n.confirmPasswordLabel,
          hintText: l10n.confirmPasswordHint,
          controller: _confirmPasswordController,
          margin: EdgeInsets.zero,
        ),
        if (!_passwordsMatch && _confirmPasswordController.text.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: 0.5.h, left: 1.w),
            child: Text(
              l10n.passwordsDoNotMatch,
              style: TextStyle(color: Colors.red[400], fontSize: 12.sp),
            ),
          ),
      ],
    );
  }

  Widget _buildPasswordStrengthIndicator(
    double strength,
    String text,
    Color color,
  ) {
    return Row(
      children: [
        Expanded(
          flex: (strength * 10).toInt(),
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        SizedBox(width: 2.w),
        Expanded(
          flex: ((1.0 - strength) * 10).toInt().clamp(0, 10),
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 11.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
