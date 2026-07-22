import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/styles/app_theme.dart';
import '../../auth/auth_controller.dart';

class AdminDrawer extends ConsumerWidget {
  const AdminDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dividerColor = isDark
        ? AppColors.white.withOpacity(0.08)
        : AppColors.borderLight;

    return Drawer(
      backgroundColor: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, ref),
            Divider(color: dividerColor, height: 1),
            SizedBox(height: 1.0 * 8),
            _buildDrawerItem(
              context: context,
              icon: Icons.people_outline,
              title: AppLocalizations.of(context)!.adminUsers,
              onTap: () {
                Navigator.pop(context);
                context.push('/admin/users');
              },
            ),
            _buildDrawerItem(
              context: context,
              icon: Icons.restaurant_menu_outlined,
              title: AppLocalizations.of(context)!.adminMenu,
              onTap: () {
                Navigator.pop(context);
                context.push('/admin/menu');
              },
            ),
            _buildDrawerItem(
              context: context,
              icon: Icons.person_outline,
              title: AppLocalizations.of(context)!.homeProfile,
              onTap: () {
                Navigator.pop(context);
                context.push('/admin/profile');
              },
            ),
            const Spacer(),
            Divider(color: dividerColor, height: 1),
            _buildDrawerItem(
              context: context,
              icon: Icons.logout,
              title: AppLocalizations.of(context)!.homeLogout,
              textColor: Colors.redAccent,
              iconColor: Colors.redAccent,
              onTap: () {
                _showLogoutDialog(context, ref);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final currentThemeMode = ref.watch(themeProvider);
    final isDarkLogo = currentThemeMode == ThemeMode.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: AppColors.primary.withOpacity(0.12),
            child: ClipOval(
              child: Image.asset(
                isDarkLogo
                    ? 'assets/logos/appdarkicon-removebg-preview.png'
                    : 'assets/logos/appicon-removebg-preview.png',
                width: 46,
                height: 46,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.account_circle,
                  size: 50,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            AppLocalizations.of(context)!.adminPanelTitle,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            AppLocalizations.of(context)!.adminPanelSubtitle,
            style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppColors.muted),
      title: Text(
        title,
        style: textTheme.bodyLarge?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
          TextButton(
            onPressed: () {
              ref.read(authControllerProvider.notifier).logout();
              context.go('/auth');
            },
            child: Text(
              AppLocalizations.of(context)!.homeLogout,
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
