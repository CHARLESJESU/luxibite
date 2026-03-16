import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/storage_service.dart';
import '../../auth/auth_controller.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ProfileScreen extends ConsumerWidget {
  final VoidCallback? onBackPressed;

  const ProfileScreen({Key? key, this.onBackPressed}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        leading: onBackPressed != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: onBackPressed,
              )
            : null,
        title: Text(
          l10n.homeProfile,
          style: textTheme.titleLarge?.copyWith(
            fontSize: 15.5.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Profile Header ──────────────────────────────
            Center(
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryDark],
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 12.w,
                          backgroundColor: AppColors.primary.withOpacity(0.2),
                          child: Icon(
                            Icons.person,
                            size: 15.w,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Jane Doe',
                        style: textTheme.titleLarge?.copyWith(
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        'jane.doe@email.com',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),
                )
                .animate()
                .fadeIn(duration: 600.ms, curve: Curves.easeOutQuad)
                .slideY(begin: -0.2, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 4.h),

            // ── Account Section ─────────────────────────────
            Text(
                  'Account',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5.sp,
                  ),
                )
                .animate()
                .fadeIn(
                  delay: 100.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 1.5.h),
            _buildProfileMenuItem(
                  context,
                  Icons.person_outline,
                  'Personal Information',
                  () {},
                )
                .animate()
                .fadeIn(
                  delay: 150.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 1.h),
            _buildProfileMenuItem(
                  context,
                  Icons.location_on_outlined,
                  'My Addresses',
                  () {},
                )
                .animate()
                .fadeIn(
                  delay: 200.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 1.h),
            _buildProfileMenuItem(
                  context,
                  Icons.credit_card_outlined,
                  'Payment Methods',
                  () {},
                )
                .animate()
                .fadeIn(
                  delay: 250.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 1.h),
            _buildProfileMenuItem(
                  context,
                  Icons.history_outlined,
                  'Order History',
                  () {},
                )
                .animate()
                .fadeIn(
                  delay: 300.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 3.h),

            // ── Settings Section ────────────────────────────
            Text(
                  'Settings',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5.sp,
                  ),
                )
                .animate()
                .fadeIn(
                  delay: 350.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 1.5.h),
            _buildSettingsToggle(
                  context,
                  Icons.notifications_outlined,
                  'Notifications',
                  true,
                  (value) {},
                )
                .animate()
                .fadeIn(
                  delay: 400.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 1.h),
            _buildAppearanceSettings(context)
                .animate()
                .fadeIn(
                  delay: 450.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 3.h),

            // ── Support & Legal Section ─────────────────────
            Text(
                  'Support & Legal',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5.sp,
                  ),
                )
                .animate()
                .fadeIn(
                  delay: 500.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 1.5.h),
            _buildProfileMenuItem(
                  context,
                  Icons.help_outline,
                  'Help & Support',
                  () {},
                )
                .animate()
                .fadeIn(
                  delay: 550.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 1.h),
            _buildProfileMenuItem(context, Icons.info_outline, 'About', () {})
                .animate()
                .fadeIn(
                  delay: 600.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 3.h),

            // ── Logout Button ───────────────────────────────
            SizedBox(
                  width: double.infinity,
                  height: 5.5.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[400],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 4,
                    ),
                    onPressed: () => _handleLogout(context, ref),
                    child: Text(
                      l10n.homeLogout,
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.white,
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
                .animate()
                .fadeIn(
                  delay: 650.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideY(begin: 0.2, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 3.h),
          ],
        ),
      ),
    );
  }

  // ── Profile Menu Item ────────────────────────────────────────────────────
  Widget _buildProfileMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.8.h),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.muted.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 5.w),
                ),
                SizedBox(width: 3.w),
                Text(
                  title,
                  style: textTheme.bodyLarge?.copyWith(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Icon(Icons.arrow_forward_ios, color: AppColors.muted, size: 4.w),
          ],
        ),
      ),
    );
  }

  // ── Settings Toggle ──────────────────────────────────────────────────────
  Widget _buildSettingsToggle(
    BuildContext context,
    IconData icon,
    String title,
    bool value,
    Function(bool) onChanged,
  ) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.8.h),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.muted.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary, size: 5.w),
              ),
              SizedBox(width: 3.w),
              Text(
                title,
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  // ── Appearance Settings ──────────────────────────────────────────────────
  Widget _buildAppearanceSettings(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.8.h),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.muted.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.palette_outlined,
                  color: AppColors.primary,
                  size: 5.w,
                ),
              ),
              SizedBox(width: 3.w),
              Text(
                'Appearance',
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.5.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildThemeChip(context, 'Light', Icons.light_mode),
              _buildThemeChip(context, 'Dark', Icons.dark_mode),
              _buildThemeChip(context, 'System', Icons.brightness_auto),
            ],
          ),
        ],
      ),
    );
  }

  // ── Theme Chip ───────────────────────────────────────────────────────────
  Widget _buildThemeChip(BuildContext context, String label, IconData icon) {
    final textTheme = Theme.of(context).textTheme;
    final isSelected = label == 'Dark';

    return GestureDetector(
      onTap: () {},
      child: Chip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 4.w,
              color: isSelected ? AppColors.white : AppColors.muted,
            ),
            SizedBox(width: 1.w),
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: isSelected ? AppColors.white : AppColors.muted,
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        backgroundColor: isSelected
            ? AppColors.primary
            : AppColors.muted.withOpacity(0.1),
        side: BorderSide(
          color: isSelected
              ? AppColors.primary
              : AppColors.muted.withOpacity(0.2),
        ),
      ),
    );
  }

  // ── Handle Logout ────────────────────────────────────────────────────────
  void _handleLogout(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            l10n.homeConfirmLogoutTitle,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 15.5.sp,
            ),
          ),
          content: Text(
            l10n.homeConfirmLogoutMessage,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.muted,
              fontSize: 13.sp,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                l10n.homeCancel,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.muted,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[400],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              onPressed: () async {
                Navigator.pop(context);
                try {
                  // Clear storage and logout from auth controller
                  await ref.read(storageServiceProvider).delete();
                  ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) {
                    // Navigation to auth will happen via auth state listener
                  }
                } catch (e) {
                  // If storage deletion fails, still logout
                  ref.read(authControllerProvider.notifier).logout();
                }
              },
              child: Text(
                l10n.homeLogout,
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
