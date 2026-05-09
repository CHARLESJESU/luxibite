import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/styles/text_styles.dart';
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(usersControllerProvider);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      endDrawer: const AdminDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Users', style: AppTextStyles.title),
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
                  Text(
                    state.errorMessage!,
                    style: AppTextStyles.normal.copyWith(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        ref.read(usersControllerProvider.notifier).fetchUsers(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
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
              child: Column(
                children: [
                  _buildTableHeader(),
                  Expanded(
                    child: state.filteredUsers?.isEmpty ?? true
                        ? Center(
                            child: Text(
                              'No users found',
                              style: AppTextStyles.normal.copyWith(color: AppColors.muted),
                            ),
                          )
                        : ListView.separated(
                            padding: EdgeInsets.only(bottom: 2.h),
                            itemCount: state.filteredUsers!.length,
                            separatorBuilder: (context, index) => Divider(
                              color: AppColors.white.withOpacity(0.05),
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
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.all(4.w),
      child: TextField(
        controller: _searchController,
        onChanged: (value) =>
            ref.read(usersControllerProvider.notifier).updateSearchQuery(value),
        style: AppTextStyles.normal.copyWith(color: AppColors.white),
        decoration: InputDecoration(
          hintText: 'Search users by name or email...',
          hintStyle: AppTextStyles.normal.copyWith(color: AppColors.muted),
          prefixIcon: const Icon(Icons.search, color: AppColors.muted),
          filled: true,
          fillColor: AppColors.surface.withOpacity(0.3),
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
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      margin: EdgeInsets.symmetric(horizontal: 2.w),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              'USER',
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.muted,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              'CONTACT',
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.muted,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              'LOCATION',
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.muted,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'ROLE',
              textAlign: TextAlign.end,
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.muted,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserRow(AdminUser user) {
    final initials = user.username != null && user.username!.isNotEmpty
        ? user.username!.split(' ').map((e) => e[0]).take(2).join().toUpperCase()
        : '?';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Row(
        children: [
          // User Column
          Expanded(
            flex: 4,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary.withOpacity(0.15),
                  child: Text(
                    initials,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Text(
                    user.username ?? 'Unknown',
                    style: AppTextStyles.normal.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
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
                        style: AppTextStyles.label.copyWith(
                          fontSize: 9.sp,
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
                      style: AppTextStyles.label.copyWith(
                        fontSize: 9.sp,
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
                    style: AppTextStyles.label.copyWith(
                      fontSize: 9.sp,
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
            child: Text(
              user.isrestaurentowner == true ? 'Owner' : 'Customer',
              textAlign: TextAlign.end,
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.muted.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
