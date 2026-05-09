import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/styles/text_styles.dart';
import '../../auth/auth_controller.dart';

class AdminDrawer extends ConsumerWidget {
  const AdminDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
        children: [
          _buildHeader(context),
          Divider(color: AppColors.white.withOpacity(0.05)),
          _buildDrawerItem(
            context: context,
            icon: Icons.people_outline,
            title: 'Users',
            onTap: () {
              Navigator.pop(context);
              context.push('/admin/users');
            },
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.person_outline,
            title: 'Profile',
            onTap: () {
              Navigator.pop(context);
              context.push('/admin/profile');
            },
          ),

          const Spacer(),
          Divider(color: AppColors.white.withOpacity(0.05)),
          _buildDrawerItem(
            context: context,
            icon: Icons.logout,
            title: 'Logout',
            textColor: Colors.redAccent,
            iconColor: Colors.redAccent,
            onTap: () {
              _showLogoutDialog(context, ref);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: const Icon(Icons.account_circle, size: 50, color: AppColors.primary),
          ),
          const SizedBox(height: 15),
          Text('Admin Panel', style: AppTextStyles.title),
          Text('restaurant@example.com', style: AppTextStyles.label.copyWith(color: AppColors.muted)),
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
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppColors.muted),
      title: Text(
        title,
        style: AppTextStyles.normal.copyWith(
          color: textColor ?? AppColors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Logout', style: AppTextStyles.title),
        content: Text('Are you sure you want to logout?', style: AppTextStyles.normal),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTextStyles.label.copyWith(color: AppColors.muted)),
          ),
          TextButton(
            onPressed: () {
              ref.read(authControllerProvider.notifier).logout();
              context.go('/auth');
            },
            child: Text('Logout', style: AppTextStyles.label.copyWith(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
