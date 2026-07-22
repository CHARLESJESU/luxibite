import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/featureapiconnection/api_url.dart';
import '../../../core/styles/logger.dart';
import '../../../core/styles/toastification.dart';
import '../../../core/widgets/app_loader.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';

class AdminRestaurantSelectScreen extends ConsumerStatefulWidget {
  final String userCode;
  const AdminRestaurantSelectScreen({Key? key, required this.userCode}) : super(key: key);

  @override
  ConsumerState<AdminRestaurantSelectScreen> createState() => _AdminRestaurantSelectScreenState();
}

class _AdminRestaurantSelectScreenState extends ConsumerState<AdminRestaurantSelectScreen> {
  final _dio = Dio();
  bool _isLoading = true;
  List<dynamic> _restaurants = [];
  String? _selectedRestaurantCode;
  bool _isLinking = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchRestaurants();
  }

  Future<void> _fetchRestaurants() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final url = '${ApiUrl.baseUrl}/api/Myfuture/${widget.userCode}/adminrestaurantdetails';
      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data['responseData'] is List) {
          _restaurants = data['responseData'] as List;
        }
      }
    } catch (e) {
      appLogger.e('Error fetching admin restaurants', error: e);
      if (mounted) {
        _errorMessage = AppLocalizations.of(context)!.restNoFound;
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _linkRestaurant() async {
    if (_selectedRestaurantCode == null) return;

    setState(() => _isLinking = true);
    try {
      final apiService = ref.read(apiServiceProvider);
      final response = await apiService.updateLinkedRestaurantCode(
        userCode: widget.userCode,
        restaurantCode: _selectedRestaurantCode,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Update local storage
        final storageService = ref.read(storageServiceProvider);
        final userData = await storageService.get() ?? {};
        userData['linkedrestaurantcode'] = _selectedRestaurantCode;
        await storageService.save(userData);

        if (mounted) {
          AppToast.success(context, 'Restaurant linked successfully');
          context.go('/admin');
        }
      } else {
        if (mounted) AppToast.failure(context, 'Failed to link restaurant');
      }
    } catch (e) {
      appLogger.e('Error linking restaurant', error: e);
      if (mounted) AppToast.failure(context, 'Error linking restaurant');
    } finally {
      if (mounted) setState(() => _isLinking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Select Restaurant'),
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
      ),
      body: _isLoading
          ? const AppLoader()
          : _restaurants.isEmpty
              ? _buildEmptyState(context)
              : _buildListState(context),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant_menu, size: 48.sp, color: AppColors.muted),
            SizedBox(height: 2.h),
            Text(
              _errorMessage != null ? _errorMessage! : 'No restaurant registered',
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 1.h),
            Text(
              _errorMessage != null
                  ? 'Pull to refresh or try again.'
                  : 'You haven\'t registered any restaurants yet.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),
            SizedBox(height: 4.h),
            ElevatedButton(
              onPressed: () {
                context.push('/register-restaurant', extra: widget.userCode).then((_) {
                  _fetchRestaurants();
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 1.5.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('Register New Restaurant', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            if (_errorMessage != null) ...[
              SizedBox(height: 2.h),
              TextButton(
                onPressed: _fetchRestaurants,
                child: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildListState(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(4.w),
          child: Text(
            'Select a restaurant to manage',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            itemCount: _restaurants.length,
            itemBuilder: (context, index) {
              final restaurant = _restaurants[index];
              final name = restaurant['restaurantName'] ?? 'Unknown Restaurant';
              final code = restaurant['restaurantCode'];
              final type = restaurant['restaurantType'] ?? '';

              final isSelected = _selectedRestaurantCode == code;

              return Padding(
                padding: EdgeInsets.only(bottom: 1.5.h),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedRestaurantCode = code;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withOpacity(0.1)
                          : theme.cardColor,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : (isDark ? Colors.white12 : AppColors.borderLight),
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: isSelected
                          ? []
                          : [
                              BoxShadow(
                                color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(3.w),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.restaurant, color: AppColors.primary),
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              if (type.isNotEmpty) ...[
                                SizedBox(height: 0.5.h),
                                Text(
                                  type,
                                  style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (isSelected) Icon(Icons.check_circle, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: theme.cardColor,
            border: isDark
                ? null
                : Border(top: BorderSide(color: AppColors.borderLight, width: 1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      context.push('/register-restaurant', extra: widget.userCode).then((_) {
                        _fetchRestaurants();
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Register New', style: textTheme.bodyMedium),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _selectedRestaurantCode == null || _isLinking ? null : _linkRestaurant,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      disabledBackgroundColor: AppColors.primary.withOpacity(0.5),
                    ),
                    child: _isLinking
                        ? SizedBox(height: 2.h, width: 2.h, child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text('Continue', style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
