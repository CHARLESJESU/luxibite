import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:myfutureapp/core/styles/logger.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/featureapiconnection/api_url.dart';
import '../../../core/styles/toastification.dart';

class RegisterRestaurantScreen extends StatefulWidget {
  final String userCode;
  const RegisterRestaurantScreen({Key? key, required this.userCode})
    : super(key: key);

  @override
  State<RegisterRestaurantScreen> createState() =>
      _RegisterRestaurantScreenState();
}

class _RegisterRestaurantScreenState extends State<RegisterRestaurantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dio = Dio();
  bool _isLoading = false;

  // Controllers - Basic Info
  final _nameCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  bool _isPureVeg = false;

  // Controllers - Owner Details
  final _ownerNameCtrl = TextEditingController();
  final _ownerMobileCtrl = TextEditingController();
  final _ownerEmailCtrl = TextEditingController();

  // Controllers - Address
  final _buildingCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();

  // Controllers - Operations & Compliance
  final _gstCtrl = TextEditingController();
  final _fssaiCtrl = TextEditingController();
  final _openingTimeCtrl = TextEditingController();
  final _closingTimeCtrl = TextEditingController();
  bool _supportsDineIn = true;
  bool _supportsDelivery = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _typeCtrl.dispose();
    _contactCtrl.dispose();
    _ownerNameCtrl.dispose();
    _ownerMobileCtrl.dispose();
    _ownerEmailCtrl.dispose();
    _buildingCtrl.dispose();
    _areaCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _countryCtrl.dispose();
    _pincodeCtrl.dispose();
    _gstCtrl.dispose();
    _fssaiCtrl.dispose();
    _openingTimeCtrl.dispose();
    _closingTimeCtrl.dispose();
    super.dispose();
  }

  Future<void> _registerRestaurant() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final url = '${ApiUrl.baseUrl}/api/Myfuture/adminrestaurentregistration';
      appLogger.i("api calling");
      final payload = {
        "userCode": widget.userCode,
        "restaurantName": _nameCtrl.text.trim(),
        "restaurantType": _typeCtrl.text.trim(),
        "restaurantcontactNumber": _contactCtrl.text.trim(),
        "ownerName": _ownerNameCtrl.text.trim(),
        "ownerMobileNumber": _ownerMobileCtrl.text.trim(),
        "ownerEmail": _ownerEmailCtrl.text.trim(),
        "address": {
          "buildingNameandstreet": _buildingCtrl.text.trim(),
          "area": _areaCtrl.text.trim(),
          "city": _cityCtrl.text.trim(),
          "state": _stateCtrl.text.trim(),
          "country": _countryCtrl.text.trim(),
          "pincode": _pincodeCtrl.text.trim(),
        },
        "gstNumber": _gstCtrl.text.trim(),
        "fssaiLicenseNumber": _fssaiCtrl.text.trim(),
        "openingTime": _openingTimeCtrl.text.trim(),
        "closingTime": _closingTimeCtrl.text.trim(),
        "isPureVeg": _isPureVeg,
        "supportsDineIn": _supportsDineIn,
        "supportsDelivery": _supportsDelivery,
      };

      final response = await _dio.post(url, data: payload);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          AppToast.success(context, 'Restaurant registered successfully');
          context.pop(); // Go back to list screen
        }
      } else {
        if (mounted) AppToast.failure(context, 'Failed to register restaurant');
      }
    } catch (e) {
      appLogger.e('Error registering restaurant', error: e);
      if (mounted) AppToast.failure(context, 'Error registering restaurant');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
          color: Colors.black.withOpacity(isDark ? 0.25 : 0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 18.sp),
          SizedBox(width: 2.w),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    String hint,
    TextEditingController controller, {
    bool isHalf = false,
    TextInputType? keyboardType,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final field = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted),
        ),
        SizedBox(height: 1.h),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: theme.textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.muted.withOpacity(0.6),
            ),
            filled: true,
            fillColor: isDark ? AppColors.surface : AppColors.surfaceLight,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 4.w,
              vertical: 1.5.h,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: isDark
                  ? BorderSide.none
                  : BorderSide(color: AppColors.borderLight, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: isDark
                  ? BorderSide.none
                  : BorderSide(color: AppColors.borderLight, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Required';
            }
            return null;
          },
        ),
        SizedBox(height: 2.h),
      ],
    );

    if (isHalf) {
      return Expanded(child: field);
    }
    return field;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Register New Restaurant',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(4.w),
          children: [
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: _cardDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
            // Basic Information
            _buildSectionHeader('Basic Information', Icons.language),
            Row(
              children: [
                _buildTextField(
                  'Restaurant Name',
                  'e.g. Spice Garden',
                  _nameCtrl,
                  isHalf: true,
                ),
                SizedBox(width: 4.w),
                _buildTextField(
                  'Restaurant Type',
                  'e.g. Multi-Cuisine',
                  _typeCtrl,
                  isHalf: true,
                ),
              ],
            ),
            Row(
              children: [
                _buildTextField(
                  'Contact Number',
                  'e.g. 04425678901',
                  _contactCtrl,
                  isHalf: true,
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pure Veg?',
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
                      ),
                      SizedBox(height: 1.h),
                      Row(
                        children: [
                          Checkbox(
                            value: _isPureVeg,
                            onChanged: (val) =>
                                setState(() => _isPureVeg = val ?? false),
                            activeColor: AppColors.primary,
                            checkColor: Colors.white,
                          ),
                          Expanded(
                            child: Text(
                              'Yes, this is a Pure Veg restaurant',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                    ],
                  ),
                ),
              ],
            ),

            // Owner Details
            _buildSectionHeader('Owner Details', Icons.security),
            Row(
              children: [
                _buildTextField('Owner Name', '', _ownerNameCtrl, isHalf: true),
                SizedBox(width: 4.w),
                _buildTextField(
                  'Owner Mobile',
                  '',
                  _ownerMobileCtrl,
                  isHalf: true,
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),
            _buildTextField(
              'Owner Email',
              '',
              _ownerEmailCtrl,
              keyboardType: TextInputType.emailAddress,
            ),

            // Address
            _buildSectionHeader('Address', Icons.language),
            Row(
              children: [
                _buildTextField(
                  'Building / Street',
                  '',
                  _buildingCtrl,
                  isHalf: true,
                ),
                SizedBox(width: 4.w),
                _buildTextField('Area', '', _areaCtrl, isHalf: true),
              ],
            ),
            Row(
              children: [
                _buildTextField('City', '', _cityCtrl, isHalf: true),
                SizedBox(width: 4.w),
                _buildTextField('State', '', _stateCtrl, isHalf: true),
              ],
            ),
            Row(
              children: [
                _buildTextField('Country', '', _countryCtrl, isHalf: true),
                SizedBox(width: 4.w),
                _buildTextField(
                  'Pincode',
                  '',
                  _pincodeCtrl,
                  isHalf: true,
                  keyboardType: TextInputType.number,
                ),
              ],
            ),

            // Operations & Compliance
            _buildSectionHeader('Operations & Compliance', Icons.phone_android),
            Row(
              children: [
                _buildTextField('GST Number', '', _gstCtrl, isHalf: true),
                SizedBox(width: 4.w),
                _buildTextField('FSSAI License', '', _fssaiCtrl, isHalf: true),
              ],
            ),
            Row(
              children: [
                _buildTextField(
                  'Opening Time',
                  'e.g. 09:00 AM',
                  _openingTimeCtrl,
                  isHalf: true,
                ),
                SizedBox(width: 4.w),
                _buildTextField(
                  'Closing Time',
                  'e.g. 11:00 PM',
                  _closingTimeCtrl,
                  isHalf: true,
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Checkbox(
                        value: _supportsDineIn,
                        onChanged: (val) =>
                            setState(() => _supportsDineIn = val ?? false),
                        activeColor: AppColors.primary,
                        checkColor: Colors.white,
                      ),
                      Text(
                        'Supports Dine-In',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Checkbox(
                        value: _supportsDelivery,
                        onChanged: (val) =>
                            setState(() => _supportsDelivery = val ?? false),
                        activeColor: AppColors.primary,
                        checkColor: Colors.white,
                      ),
                      Text(
                        'Supports Delivery',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
                ],
              ),
            ),
            SizedBox(height: 4.h),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isLoading ? null : () => context.pop(),
                  child: Text(
                    'Cancel',
                    style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                  ),
                ),
                SizedBox(width: 4.w),
                ElevatedButton(
                  onPressed: _isLoading ? null : _registerRestaurant,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 2.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? SizedBox(
                          height: 2.h,
                          width: 2.h,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Register Restaurant',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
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
    );
  }
}
