import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:sizer/sizer.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/featureapiconnection/api_url.dart';
import '../../../core/styles/toastification.dart';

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

  @override
  void initState() {
    super.initState();
    _fetchRestaurants();
  }

  Future<void> _fetchRestaurants() async {
    setState(() => _isLoading = true);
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
      // Ignore errors and keep list empty
      debugPrint("Error fetching admin restaurants: $e");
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
      if (mounted) AppToast.failure(context, 'Error linking restaurant');
    } finally {
      if (mounted) setState(() => _isLinking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Restaurant'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _restaurants.isEmpty
              ? _buildEmptyState()
              : _buildListState(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant_menu, size: 48.sp, color: AppColors.muted),
          SizedBox(height: 2.h),
          Text(
            'No restaurant registered',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          SizedBox(height: 1.h),
          Text(
            'You haven\'t registered any restaurants yet.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.muted,
                ),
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
            child: Text('Register New Restaurant', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildListState() {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(4.w),
          child: Text(
            'Select a restaurant to manage',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _restaurants.length,
            itemBuilder: (context, index) {
              final restaurant = _restaurants[index];
              final name = restaurant['restaurantName'] ?? 'Unknown Restaurant';
              final code = restaurant['restaurantCode'];
              final type = restaurant['restaurantType'] ?? '';
              
              final isSelected = _selectedRestaurantCode == code;
              
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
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
                      color: isSelected ? AppColors.primary.withOpacity(0.1) : AppColors.surface,
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.muted.withOpacity(0.3),
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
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
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.white,
                                    ),
                              ),
                              if (type.isNotEmpty) ...[
                                SizedBox(height: 0.5.h),
                                Text(
                                  type,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.muted,
                                      ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle, color: AppColors.primary),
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
            color: Theme.of(context).cardColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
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
                    child: Text('Register New', style: TextStyle(fontSize: 12.sp)),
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
                        : Text('Continue', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold)),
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
