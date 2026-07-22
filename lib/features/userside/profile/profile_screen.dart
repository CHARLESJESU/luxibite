import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/app_theme.dart';
import '../../auth/auth_controller.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'profile_controller.dart';
import 'personal_info_screen.dart';
import 'restaurant_detail_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final VoidCallback? onBackPressed;

  const ProfileScreen({Key? key, this.onBackPressed}) : super(key: key);

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(profileControllerProvider.notifier).loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final profileState = ref.watch(profileControllerProvider);
    final profile = profileState.profile;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        leading: widget.onBackPressed != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: widget.onBackPressed,
              )
            : null,
        title: Text(
          AppLocalizations.of(context)!.homeProfile,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 3.5.h),
                  decoration: _cardDecoration(context, radius: 24),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(1.w),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryDark],
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 12.w,
                          backgroundColor: AppColors.primary.withOpacity(0.15),
                          child: Icon(
                            Icons.person,
                            size: 13.w,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        profile?.username ?? 'User',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        profile?.useremail ?? '',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                )
                .animate()
                .fadeIn(duration: 600.ms, curve: Curves.easeOutQuad)
                .slideY(begin: -0.2, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 4.h),
            Text(
                  AppLocalizations.of(context)!.profileAccount,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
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
                  AppLocalizations.of(context)!.profilePersonalInfo,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PersonalInfoScreen(),
                      ),
                    );
                  },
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
                  Icons.restaurant_outlined,
                  AppLocalizations.of(context)!.profileRestaurantDetail,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RestaurantDetailScreen(),
                      ),
                    );
                  },
                )
                .animate()
                .fadeIn(
                  delay: 200.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 1.h),
            // removed My Addresses, Payment Methods, Order History; replaced with Restaurant Detail above
            SizedBox(height: 3.h),
            Text(
                  AppLocalizations.of(context)!.profileSettings,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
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
                  AppLocalizations.of(context)!.profileNotifications,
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
            _buildAppearanceSettings(context, ref)
                .animate()
                .fadeIn(
                  delay: 450.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 3.h),
            Text(
                  AppLocalizations.of(context)!.profileSupportLegal,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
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
            _buildProfileMenuItem(context, Icons.info_outline, AppLocalizations.of(context)!.profileAbout, () {})
                .animate()
                .fadeIn(
                  delay: 600.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutQuad,
                )
                .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
            SizedBox(height: 3.h),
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
                      AppLocalizations.of(context)!.homeLogout,
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.white,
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

  // ── Helper: Card decoration (bordered in light, shadow-only in dark) ────
  BoxDecoration _cardDecoration(BuildContext context, {double radius = 15}) {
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
        decoration: _cardDecoration(context),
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
      decoration: _cardDecoration(context),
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

  Widget _buildAppearanceSettings(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    final currentMode = ref.watch(themeProvider);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.8.h),
      decoration: _cardDecoration(context),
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
                AppLocalizations.of(context)!.profileAppearance,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.5.h),
          Wrap(
            alignment: WrapAlignment.spaceEvenly,
            spacing: 2.w,
            runSpacing: 1.h,
            children: [
              _buildThemeChip(
                context,
                AppLocalizations.of(context)!.themeLight,
                Icons.light_mode,
                isSelected: currentMode == ThemeMode.light,
                onTap: () => ref
                    .read(themeProvider.notifier)
                    .setThemeMode(ThemeMode.light),
              ),
              _buildThemeChip(
                context,
                AppLocalizations.of(context)!.themeDark,
                Icons.dark_mode,
                isSelected: currentMode == ThemeMode.dark,
                onTap: () => ref
                    .read(themeProvider.notifier)
                    .setThemeMode(ThemeMode.dark),
              ),
              _buildThemeChip(
                context,
                AppLocalizations.of(context)!.themeSystem,
                Icons.brightness_auto,
                isSelected: currentMode == ThemeMode.system,
                onTap: () => ref
                    .read(themeProvider.notifier)
                    .setThemeMode(ThemeMode.system),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildThemeChip(
    BuildContext context,
    String label,
    IconData icon, {
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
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

  void _handleLogout(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    bool isLoggingOut = false;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, setDialogState) {
        return AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            AppLocalizations.of(context)!.homeConfirmLogoutTitle,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          content: Text(
            AppLocalizations.of(context)!.homeConfirmLogoutMessage,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                AppLocalizations.of(context)!.homeCancel,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.muted,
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
              onPressed: isLoggingOut
                  ? null
                  : () async {
                      setDialogState(() => isLoggingOut = true);
                      try {
                        await ref.read(storageServiceProvider).delete();
                        ref.read(authControllerProvider.notifier).logout();
                      } catch (e) {
                        ref.read(authControllerProvider.notifier).logout();
                      } finally {
                        if (context.mounted) {
                          Navigator.pop(context);
                          context.go('/auth');
                        }
                      }
                    },
              child: isLoggingOut
                  ? SizedBox(
                      width: 4.w,
                      height: 4.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      AppLocalizations.of(context)!.homeLogout,
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        );
        });
      },
    );
  }
}
