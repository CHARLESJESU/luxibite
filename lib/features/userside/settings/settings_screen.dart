import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/app_theme.dart';
import '../../../core/styles/toastification.dart';
import '../../auth/widgets/auth_password_field.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;
    final currentThemeMode = ref.watch(themeProvider);
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(
          l10n.settingsTitle,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 2.h),

              // Theme Settings
              _buildSettingSection(
                context,
                l10n.settingsTheme,
                Icons.palette_outlined,
                child: Column(
                  children: [
                    _buildThemeOption(
                      context,
                      ref,
                      l10n.themeLight,
                      ThemeMode.light,
                      currentThemeMode,
                      Icons.light_mode,
                    ),
                    _buildThemeOption(
                      context,
                      ref,
                      l10n.themeDark,
                      ThemeMode.dark,
                      currentThemeMode,
                      Icons.dark_mode,
                    ),
                    _buildThemeOption(
                      context,
                      ref,
                      l10n.themeSystem,
                      ThemeMode.system,
                      currentThemeMode,
                      Icons.settings_system_daydream,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 3.h),

              // Language Settings
              _buildSettingSection(
                context,
                l10n.settingsLanguage,
                Icons.language,
                child: Column(
                  children: [
                    _buildLanguageOption(
                      context,
                      ref,
                      l10n.languageEnglish,
                      const Locale('en'),
                      currentLocale,
                    ),
                    _buildLanguageOption(
                      context,
                      ref,
                      l10n.languageHindi,
                      const Locale('hi'),
                      currentLocale,
                    ),
                    _buildLanguageOption(
                      context,
                      ref,
                      l10n.languageTamil,
                      const Locale('ta'),
                      currentLocale,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 3.h),

              // Storage Section
              _buildSettingTile(
                context,
                l10n.settingsLocalStorage,
                Icons.storage,
                () => _showLocalStorageDialog(context, ref, l10n),
              ),

              SizedBox(height: 2.h),

              // Change Password
              _buildSettingTile(
                context,
                l10n.settingsChangePassword,
                Icons.lock_outline,
                () => showDialog(
                  context: context,
                  builder: (_) => const _ChangePasswordDialog(),
                ),
              ),

              SizedBox(height: 2.h),

              // About Section
              _buildSettingTile(
                context,
                l10n.settingsAbout,
                Icons.info_outline,
                () {
                  // TODO: Navigate to about page
                  AppToast.info(context, l10n.aboutPageComingSoon);
                },
              ),

              SizedBox(height: 2.h),

              // Privacy Policy
              _buildSettingTile(
                context,
                l10n.settingsPrivacy,
                Icons.privacy_tip_outlined,
                () {
                  // TODO: Open privacy policy
                  AppToast.info(context, l10n.privacyPolicyComingSoon);
                },
              ),

              SizedBox(height: 2.h),

              // Terms & Conditions
              _buildSettingTile(
                context,
                l10n.settingsTerms,
                Icons.article_outlined,
                () {
                  // TODO: Open terms & conditions
                  AppToast.info(context, l10n.termsConditionsComingSoon);
                },
              ),

              SizedBox(height: 4.h),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helper: Card decoration (bordered in light, shadow-only in dark) ────
  BoxDecoration _cardDecoration(BuildContext context, {double radius = 16}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(radius),
      border: isDark
          ? null
          : Border.all(color: AppColors.borderLight, width: 1),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _buildSettingSection(
    BuildContext context,
    String title,
    IconData icon, {
    required Widget child,
  }) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Container(
      width: double.infinity,
      decoration: _cardDecoration(context, radius: 16),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 5.w),
                ),
                SizedBox(width: 3.w),
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Container(
      width: double.infinity,
      decoration: _cardDecoration(context, radius: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 5.w),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.muted,
                  size: 4.w,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    WidgetRef ref,
    String title,
    ThemeMode themeMode,
    ThemeMode currentThemeMode,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isSelected = currentThemeMode == themeMode;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          ref.read(themeProvider.notifier).setThemeMode(themeMode);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.muted,
                size: 5.w,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.bodyMedium?.copyWith(
                    color: isSelected ? AppColors.primary : null,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: AppColors.primary, size: 5.w),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption(
    BuildContext context,
    WidgetRef ref,
    String title,
    Locale locale,
    Locale currentLocale,
  ) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isSelected = currentLocale.languageCode == locale.languageCode;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          ref.read(localeProvider.notifier).setLocale(locale);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
          child: Row(
            children: [
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.bodyMedium?.copyWith(
                    color: isSelected ? AppColors.primary : null,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: AppColors.primary, size: 5.w),
            ],
          ),
        ),
      ),
    );
  }

  void _showLocalStorageDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.storage, color: AppColors.primary, size: 6.w),
              SizedBox(width: 2.w),
              Text(
                l10n.localStorageTitle,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: FutureBuilder<Map<String, dynamic>?>(
            future: ref.read(storageServiceProvider).get(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 100,
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasError) {
                return SizedBox(
                  height: 100,
                  child: Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: textTheme.bodyMedium?.copyWith(color: Colors.red),
                    ),
                  ),
                );
              }

              final data = snapshot.data;
              if (data == null || data.isEmpty) {
                return SizedBox(
                  height: 100,
                  child: Center(
                    child: Text(
                      l10n.localStorageEmpty,
                      style: textTheme.bodyMedium,
                    ),
                  ),
                );
              }

              return SizedBox(
                width: double.maxFinite,
                height: 300,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.localStorageData,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(3.w),
                        decoration: BoxDecoration(
                          color: AppColors.muted.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.muted.withOpacity(0.15),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: data.entries.map((entry) {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 0.5.h),
                              child: RichText(
                                text: TextSpan(
                                  text: '${entry.key}: ',
                                  style: textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: entry.value.toString(),
                                      style: textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                l10n.close,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ChangePasswordDialog extends ConsumerStatefulWidget {
  const _ChangePasswordDialog();

  @override
  ConsumerState<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<_ChangePasswordDialog> {
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  String? _email;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadEmail();
  }

  Future<void> _loadEmail() async {
    final userData = await ref.read(storageServiceProvider).get();
    final email = userData?['useremail'] ?? userData?['userEmail'] ?? userData?['email'];
    if (mounted) setState(() => _email = email?.toString());
  }

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (_email == null || _email!.isEmpty) return;
    if (_oldPasswordController.text.isEmpty || _newPasswordController.text.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      // Step 1: verify old password via login endpoint
      final loginResponse = await ref.read(authServiceProvider).loginUser(
            useremail: _email!,
            userpassword: _oldPasswordController.text,
          );
      final statusCode = loginResponse.data is Map ? loginResponse.data['statusCode'] : null;
      final isVerified = statusCode == 200 || statusCode == '200';

      if (!isVerified) {
        if (mounted) AppToast.failure(context, l10n.changePasswordIncorrectOld);
        return;
      }

      final userData = await ref.read(storageServiceProvider).get();
      final userCode = (userData?['usercode'] ?? userData?['userCode'])?.toString() ?? '';

      // Step 2: update password
      await ref.read(apiServiceProvider).changePassword(
            userCode: userCode,
            newPassword: _newPasswordController.text,
          );

      if (mounted) {
        AppToast.success(context, l10n.changePasswordSuccess);
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) AppToast.failure(context, l10n.changePasswordIncorrectOld);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      backgroundColor: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(Icons.lock_outline, color: AppColors.primary, size: 6.w),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              l10n.settingsChangePassword,
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_email != null)
              Padding(
                padding: EdgeInsets.only(bottom: 1.h, left: 6.w),
                child: Text(
                  _email!,
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted),
                ),
              ),
            AuthPasswordField(
              label: l10n.changePasswordCurrentPassword,
              hintText: l10n.changePasswordCurrentPassword,
              controller: _oldPasswordController,
              margin: EdgeInsets.zero,
            ),
            SizedBox(height: 2.h),
            AuthPasswordField(
              label: l10n.changePasswordNewPassword,
              hintText: l10n.changePasswordNewPassword,
              controller: _newPasswordController,
              margin: EdgeInsets.zero,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: Text(
            l10n.close,
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted, fontWeight: FontWeight.w600),
          ),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          child: _isSubmitting
              ? SizedBox(
                  width: 4.w,
                  height: 4.w,
                  child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(l10n.changePasswordSubmit),
        ),
      ],
    );
  }
}
