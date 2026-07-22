import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_colors.dart';
import '../widgets/admin_drawer.dart';
import 'users_controller.dart';
import 'users_model.dart';
import 'users_state.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  bool _loadedData = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _loadedData) return;
      _loadedData = true;
      ref.read(usersControllerProvider.notifier).fetchUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Helper: Card decoration (bordered in light, shadow-only in dark) ────
  BoxDecoration _cardDecoration(BuildContext context, {double radius = 16}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(radius),
      border: isDark ? null : Border.all(color: AppColors.borderLight, width: 1),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(usersControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      endDrawer: const AdminDrawer(),
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        title: Text('Users', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: () =>
                ref.read(usersControllerProvider.notifier).fetchUsers(),
          ),
          IconButton(
            icon: const Icon(Icons.account_circle, color: AppColors.muted),
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(UsersState state) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      children: [
        _buildSearchBar(),
        if (state.isLoading && state.users == null)
          const Expanded(
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          )
        else if (state.errorMessage != null && state.users == null)
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, color: AppColors.muted, size: 10.w),
                  SizedBox(height: 1.h),
                  Text(
                    state.errorMessage!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(color: Colors.redAccent),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        ref.read(usersControllerProvider.notifier).fetchUsers(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(usersControllerProvider.notifier).fetchUsers(),
              color: AppColors.primary,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                child: Container(
                  decoration: _cardDecoration(context),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      _buildTableHeader(),
                      Divider(height: 1, color: isDark ? Colors.white12 : AppColors.borderLight),
                      Expanded(
                        child: state.filteredUsers?.isEmpty ?? true
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.people_outline, color: AppColors.muted, size: 10.w),
                                    SizedBox(height: 1.h),
                                    Text(
                                      'No users found',
                                      style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                padding: EdgeInsets.only(bottom: 2.h),
                                itemCount: state.filteredUsers!.length,
                                separatorBuilder: (context, index) => Divider(
                                  color: isDark ? Colors.white12 : AppColors.borderLight,
                                  height: 1,
                                ),
                                itemBuilder: (context, index) {
                                  final user = state.filteredUsers![index];
                                  return _buildUserRow(user)
                                      .animate()
                                      .fadeIn(delay: (index * 50).ms)
                                      .slideX(begin: 0.05, end: 0);
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSearchBar() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.all(4.w),
      child: TextField(
        controller: _searchController,
        onChanged: (value) =>
            ref.read(usersControllerProvider.notifier).updateSearchQuery(value),
        style: theme.textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: 'Search users by name or email...',
          hintStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          prefixIcon: const Icon(Icons.search, color: AppColors.muted),
          filled: true,
          fillColor: isDark ? AppColors.surface.withOpacity(0.3) : AppColors.surfaceLight,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: AppColors.primary.withOpacity(0.5), width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.8.h),
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    final theme = Theme.of(context);
    final headerStyle = theme.textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.bold,
      color: AppColors.muted,
      letterSpacing: 1.2,
    );
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      margin: EdgeInsets.symmetric(horizontal: 2.w),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text('USER', style: headerStyle),
          ),
          Expanded(
            flex: 5,
            child: Text('CONTACT', style: headerStyle),
          ),
          Expanded(
            flex: 4,
            child: Text('LOCATION', style: headerStyle),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'ROLE',
              textAlign: TextAlign.end,
              style: headerStyle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserRow(AdminUser user) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Row(
        children: [
          // User Column
          Expanded(
            flex: 4,
            child: Text(
              user.username ?? 'Unknown',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Contact Column
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.mail_outline, size: 14, color: AppColors.muted),
                    SizedBox(width: 1.w),
                    Expanded(
                      child: Text(
                        user.useremail ?? 'No email',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 0.5.h),
                Row(
                  children: [
                    Icon(Icons.phone_outlined, size: 14, color: AppColors.muted),
                    SizedBox(width: 1.w),
                    Text(
                      user.phoneNumber ?? 'No phone',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Location Column
          Expanded(
            flex: 4,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.location_on_outlined, size: 16, color: AppColors.primary),
                SizedBox(width: 1.w),
                Expanded(
                  child: Text(
                    user.address?.locationString ?? 'No location',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Role Column
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: user.isrestaurentowner == true
                      ? AppColors.primary.withOpacity(0.15)
                      : AppColors.muted.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  user.isrestaurentowner == true ? 'Owner' : 'Customer',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                    color: user.isrestaurentowner == true
                        ? AppColors.primary
                        : AppColors.muted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
