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

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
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
        _strengthColor = AppColors.accent;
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match or are empty')),
      );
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
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;
    final currentThemeMode = ref.watch(themeProvider);
    final authState = ref.watch(authControllerProvider);

    // Listen for auth state changes
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (next is AuthSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Verification successful! Account created.'),
          ),
        );
        context.go('/'); // Go back to login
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
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 1.h),
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios,
                      color: theme.brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black,
                    ),
                    onPressed: () => context.pop(),
                  ),
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 22.w,
                          height: 22.w,
                          decoration: BoxDecoration(
                            color: const Color(0xFF332014),
                            shape: BoxShape.circle,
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
                          l10n.signUpTitle,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          l10n.signUpSubtitle,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: theme.brightness == Brightness.dark
                                ? Colors.white60
                                : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 4.h),
                  _buildFieldLabel(l10n.fullNameLabel, theme),
                  _buildTextField(
                    l10n.fullNameHint,
                    Icons.person_outline,
                    theme,
                    _fullNameController,
                  ),
                  SizedBox(height: 2.h),
                  _buildFieldLabel(l10n.contactNumberLabel, theme),
                  _buildTextField(
                    l10n.contactNumberHint,
                    Icons.phone_outlined,
                    theme,
                    _contactController,
                  ),
                  SizedBox(height: 2.h),
                  _buildFieldLabel(l10n.addressLabel, theme),
                  _buildTextField(
                    l10n.addressHint,
                    Icons.location_on_outlined,
                    theme,
                    _addressController,
                  ),
                  SizedBox(height: 2.h),
                  _buildFieldLabel(l10n.usernameLabel, theme),
                  _buildTextField(
                    l10n.usernameHint,
                    Icons.alternate_email,
                    theme,
                    _usernameController,
                  ),
                  SizedBox(height: 2.h),
                  _buildFieldLabel(l10n.createPasswordLabel, theme),
                  _buildPasswordField(
                    '••••••••',
                    _obscurePassword,
                    () => setState(() => _obscurePassword = !_obscurePassword),
                    controller: _passwordController,
                    theme: theme,
                  ),
                  if (_passwordController.text.isNotEmpty) ...[
                    SizedBox(height: 1.h),
                    _buildPasswordStrengthIndicator(
                      _passwordStrength,
                      _strengthText,
                      _strengthColor,
                    ),
                  ],
                  SizedBox(height: 2.h),
                  _buildFieldLabel(l10n.confirmPasswordLabel, theme),
                  _buildPasswordField(
                    l10n.confirmPasswordHint,
                    _obscureConfirmPassword,
                    () => setState(
                      () => _obscureConfirmPassword = !_obscureConfirmPassword,
                    ),
                    controller: _confirmPasswordController,
                    isError:
                        !_passwordsMatch &&
                        _confirmPasswordController.text.isNotEmpty,
                    theme: theme,
                  ),
                  if (!_passwordsMatch &&
                      _confirmPasswordController.text.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 0.5.h, left: 1.w),
                      child: Text(
                        l10n.passwordsDoNotMatch,
                        style: TextStyle(
                          color: Colors.red[400],
                          fontSize: 10.sp,
                        ),
                      ),
                    ),
                  SizedBox(height: 4.h),
                  SizedBox(
                    width: double.infinity,
                    height: 7.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: authState is AuthLoading
                          ? null
                          : _handleSignUp,
                      child: authState is AuthLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              l10n.signUp,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.alreadyHaveAccount,
                        style: TextStyle(
                          color: theme.brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.black54,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Text(
                          l10n.login,
                          style: const TextStyle(
                            color: AppColors.primary,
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
            // Controls (Theme & Language)
            Positioned(
              top: 2.h,
              right: 4.w,
              child: Row(
                children: [
                  PopupMenuButton<Locale>(
                    icon: Icon(
                      Icons.language,
                      color: theme.brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black,
                    ),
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
                        child: Text('Hindi'),
                      ),
                      const PopupMenuItem(
                        value: Locale('ta'),
                        child: Text('Tamil'),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {
                      ref.read(themeProvider.notifier).toggleTheme();
                    },
                    icon: Icon(
                      currentThemeMode == ThemeMode.dark
                          ? Icons.light_mode
                          : Icons.dark_mode,
                      color: theme.brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label, ThemeData theme) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Text(
        label,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTextField(
    String hint,
    IconData icon,
    ThemeData theme,
    TextEditingController controller,
  ) {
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
        controller: controller,
        style: theme.textTheme.bodyLarge,
        decoration: InputDecoration(
          prefixIcon: Icon(
            icon,
            color: theme.brightness == Brightness.dark
                ? Colors.white38
                : Colors.black38,
          ),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 2.h),
        ),
      ),
    );
  }

  Widget _buildPasswordField(
    String hint,
    bool obscure,
    VoidCallback onTap, {
    required TextEditingController controller,
    bool isError = false,
    required ThemeData theme,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isError
            ? (theme.brightness == Brightness.dark
                  ? const Color(0xFF2D1B1B)
                  : const Color(0xFFFFEBEE))
            : theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isError
              ? Colors.red.withOpacity(0.5)
              : (theme.brightness == Brightness.dark
                    ? Colors.white12
                    : Colors.black12),
        ),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: theme.textTheme.bodyLarge,
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.lock_outline,
            color: isError
                ? Colors.red[300]
                : (theme.brightness == Brightness.dark
                      ? Colors.white38
                      : Colors.black38),
          ),
          suffixIcon: IconButton(
            icon: Icon(
              obscure ? Icons.visibility_off : Icons.visibility,
              color: theme.brightness == Brightness.dark
                  ? Colors.white38
                  : Colors.black38,
            ),
            onPressed: onTap,
          ),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 2.h),
        ),
      ),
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
            fontSize: 9.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
