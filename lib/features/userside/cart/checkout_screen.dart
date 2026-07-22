import '../../../core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../restaurant/menu_screen.dart';

enum _CheckoutStep { address, payment, confirm }

class CheckoutScreen extends ConsumerStatefulWidget {
  final List<MenuItem> items;

  const CheckoutScreen({super.key, required this.items});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  _CheckoutStep _step = _CheckoutStep.address;
  bool _isLoadingUserData = true;
  bool _isSubmitting = false;
  String _customerName = 'User';
  String _phoneNumber = '';
  String _building = '';
  String _area = '';
  String _city = '';
  String _state = '';
  String _pincode = '';
  String _paymentMethod = 'upi';
  String _userCode = '';
  String _restaurantCode = '';

  @override
  void initState() {
    super.initState();
    _loadUserDetails();
  }

  Future<void> _loadUserDetails() async {
    final storage = ref.read(storageServiceProvider);
    final data = await storage.get();

    Map<String, dynamic> address = {};
    if (data?['address'] is Map<String, dynamic>) {
      address = Map<String, dynamic>.from(data?['address'] as Map);
    } else if (data?['address'] is Map) {
      address = Map<String, dynamic>.from(data?['address'] as Map);
    }

    if (!mounted) return;

    setState(() {
      _userCode = (data?['usercode'] ?? data?['userCode'] ?? '').toString();
      _restaurantCode =
          (data?['linkedrestaurantcode'] ??
                  data?['linkedRestaurantCode'] ??
                  data?['restaurantCode'] ??
                  '')
              .toString();
      _customerName =
          (data?['username'] ?? data?['userName'] ?? data?['name'] ?? 'User')
              .toString();
      _phoneNumber = (data?['phoneNumber'] ?? data?['phone'] ?? '').toString();
      _building =
          (address['buildingNameandstreet'] ??
                  data?['buildingNameandstreet'] ??
                  '')
              .toString();
      _area = (address['area'] ?? data?['area'] ?? '').toString();
      _city = (address['city'] ?? data?['city'] ?? '').toString();
      _state = (address['state'] ?? data?['state'] ?? '').toString();
      _pincode = (address['pincode'] ?? data?['pincode'] ?? '').toString();
      _isLoadingUserData = false;
    });
  }

  double get _subtotal =>
      widget.items.fold(0.0, (sum, item) => sum + (item.price * item.quantity));

  double get _deliveryFee => 5.0;

  double get _total => _subtotal + _deliveryFee;

  int get _stepIndex => _CheckoutStep.values.indexOf(_step);

  String _paymentTitle(AppLocalizations l10n) {
    switch (_paymentMethod) {
      case 'cod':
        return l10n.checkoutCod;
      case 'upi':
      default:
        return l10n.checkoutUpi;
    }
  }

  String _formattedAddress(AppLocalizations l10n) {
    final parts = <String>[];
    if (_building.trim().isNotEmpty) parts.add(_building.trim());
    if (_area.trim().isNotEmpty) parts.add(_area.trim());
    if (_city.trim().isNotEmpty) parts.add(_city.trim());
    if (_state.trim().isNotEmpty) parts.add(_state.trim());
    if (_pincode.trim().isNotEmpty) parts.add(_pincode.trim());
    return parts.isEmpty
        ? l10n.checkoutAddressNotAvailable
        : parts.join(', ');
  }

  void _goBack() {
    if (_step == _CheckoutStep.address) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _step = _CheckoutStep.values[_stepIndex - 1];
    });
  }

  void _goNext() {
    if (_step != _CheckoutStep.confirm) {
      setState(() {
        _step = _CheckoutStep.values[_stepIndex + 1];
      });
    }
  }

  Future<void> _placeOrder() async {
    if (_isSubmitting) return;

    if (_userCode.isEmpty || _restaurantCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.checkoutMissingDetails),
        ),
      );
      return;
    }

    final api = ref.read(apiServiceProvider);

    final payloadItems = widget.items
        .where((item) => item.foodCode.isNotEmpty)
        .map((item) => {'foodCode': item.foodCode, 'quantity': item.quantity})
        .toList();

    if (payloadItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.checkoutNoValidItems),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await api.placeOrder(
        userCode: _userCode,
        restaurantCode: _restaurantCode,
        items: payloadItems,
        totalAmount: _total,
        deliveryAddress: {
          'buildingNameandstreet': _building,
          'area': _area,
          'city': _city,
          'state': _state,
          'country': 'India',
          'pincode': _pincode,
        },
        orderStatus: 'Pending',
        deliveredDate: '',
        deliveredTime: '',
      );

      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          final theme = Theme.of(dialogContext);
          final textTheme = theme.textTheme;

          return AlertDialog(
            backgroundColor: theme.cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 20.w,
                  height: 20.w,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: Colors.green[400],
                    size: 10.w,
                  ),
                ).animate().scale(
                  begin: const Offset(0, 0),
                  end: const Offset(1, 1),
                  duration: 600.ms,
                  curve: Curves.easeOutBack,
                ),
                SizedBox(height: 2.h),
                Text(
                  AppLocalizations.of(context)!.checkoutOrderPlaced,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  AppLocalizations.of(context)!.checkoutDeliveredSoon,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                ),
                SizedBox(height: 1.5.h),
                Text(
                  '\$${_total.toStringAsFixed(2)}',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    Navigator.of(context).pop(true);
                  },
                  child: Text(AppLocalizations.of(context)!.checkoutContinue),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Place order failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: _goBack,
        ),
        title: Text(
          AppLocalizations.of(context)!.checkoutCheckout,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoadingUserData
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
              children: [
                _buildStepHeader(theme, textTheme),
                SizedBox(height: 2.h),
                AnimatedSwitcher(
                  duration: 300.ms,
                  child: _buildCurrentStep(context, textTheme),
                ),
                SizedBox(height: 2.h),
                _buildActionButtons(context, textTheme),
              ],
            ),
    );
  }

  Widget _buildStepHeader(ThemeData theme, TextTheme textTheme) {
    final l10n = AppLocalizations.of(context)!;
    final steps = <({String label, IconData icon})>[
      (label: l10n.checkoutAddress, icon: Icons.location_on_outlined),
      (label: l10n.checkoutPayment, icon: Icons.payment_outlined),
      (label: l10n.checkoutConfirm, icon: Icons.verified_outlined),
    ];

    return Row(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Expanded(
            child: _buildStepTile(
              label: steps[i].label,
              icon: steps[i].icon,
              isSelected: i == _stepIndex,
              isCompleted: i < _stepIndex,
              textTheme: textTheme,
              theme: theme,
            ),
          ),
          if (i != steps.length - 1) SizedBox(width: 3.w),
        ],
      ],
    );
  }

  Widget _buildStepTile({
    required String label,
    required IconData icon,
    required bool isSelected,
    required bool isCompleted,
    required TextTheme textTheme,
    required ThemeData theme,
  }) {
    final backgroundColor = isSelected || isCompleted
        ? AppColors.primary.withOpacity(0.14)
        : theme.cardColor;
    final borderColor = isSelected || isCompleted
        ? AppColors.primary
        : AppColors.muted.withOpacity(0.18);
    final textColor = isSelected || isCompleted
        ? AppColors.primary
        : AppColors.muted;

    return AnimatedContainer(
      duration: 250.ms,
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.8.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color: isSelected || isCompleted
                  ? AppColors.primary
                  : AppColors.muted.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 5.w),
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              label,
              style: textTheme.titleSmall?.copyWith(
                color: textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep(BuildContext context, TextTheme textTheme) {
    switch (_step) {
      case _CheckoutStep.address:
        return _buildAddressStep(
          context,
          textTheme,
          key: const ValueKey('address'),
        );
      case _CheckoutStep.payment:
        return _buildPaymentStep(
          context,
          textTheme,
          key: const ValueKey('payment'),
        );
      case _CheckoutStep.confirm:
        return _buildConfirmStep(
          context,
          textTheme,
          key: const ValueKey('confirm'),
        );
    }
  }

  Widget _buildAddressStep(
    BuildContext context,
    TextTheme textTheme, {
    required Key key,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      key: key,
      padding: EdgeInsets.all(4.w),
      decoration: _cardDecoration(context, radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.checkoutDeliveryAddress,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 2.h),
          _buildInfoTile(
            context: context,
            icon: Icons.person_outline,
            label: l10n.checkoutFullName,
            value: _customerName,
            textTheme: textTheme,
          ),
          SizedBox(height: 1.4.h),
          Row(
            children: [
              Expanded(
                child: _buildInfoTile(
                  context: context,
                  icon: Icons.phone_outlined,
                  label: l10n.checkoutPhoneNumber,
                  value: _phoneNumber.isEmpty
                      ? l10n.checkoutNotAvailable
                      : _phoneNumber,
                  textTheme: textTheme,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.4.h),
          _buildInfoTile(
            context: context,
            icon: Icons.location_on_outlined,
            label: l10n.checkoutAddressLabel,
            value: _formattedAddress(l10n),
            textTheme: textTheme,
            valueMaxLines: 3,
          ),
          SizedBox(height: 1.4.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(3.5.w),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              AppLocalizations.of(context)!.checkoutVerifyAddress,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentStep(
    BuildContext context,
    TextTheme textTheme, {
    required Key key,
  }) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      key: key,
      padding: EdgeInsets.all(4.w),
      decoration: _cardDecoration(context, radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.checkoutPaymentMethod,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _buildPaymentCard(
                  icon: Icons.qr_code_2_rounded,
                  title: l10n.checkoutUpi,
                  subtitle: l10n.checkoutUpiDesc,
                  isSelected: _paymentMethod == 'upi',
                  onTap: () => setState(() => _paymentMethod = 'upi'),
                  textTheme: textTheme,
                  theme: theme,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildPaymentCard(
                  icon: Icons.local_shipping_outlined,
                  title: l10n.checkoutCod,
                  subtitle: l10n.checkoutCodDesc,
                  isSelected: _paymentMethod == 'cod',
                  onTap: () => setState(() => _paymentMethod = 'cod'),
                  textTheme: textTheme,
                  theme: theme,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(3.5.w),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _paymentMethod == 'upi'
                  ? l10n.checkoutUpiSelectedNote
                  : l10n.checkoutCodSelectedNote,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
    required TextTheme textTheme,
    required ThemeData theme,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: 250.ms,
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.12)
              : theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.muted.withOpacity(0.18),
            width: 1.2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.muted,
              size: 7.w,
            ),
            SizedBox(height: 2.h),
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.primary : null,
              ),
            ),
            SizedBox(height: 0.5.h),
            Text(
              subtitle,
              style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmStep(
    BuildContext context,
    TextTheme textTheme, {
    required Key key,
  }) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: _cardDecoration(context, radius: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.checkoutOrderReview,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2.h),
              ...widget.items.asMap().entries.map((entry) {
                final item = entry.value;
                final isLast = entry.key == widget.items.length - 1;
                return Column(
                  children: [
                    Row(
                      children: [
                        if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              item.imageUrl!,
                              width: 14.w,
                              height: 14.w,
                              fit: BoxFit.cover,
                            ),
                          )
                        else
                          Container(
                            width: 14.w,
                            height: 14.w,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.fastfood_outlined,
                              color: AppColors.primary,
                              size: 7.w,
                            ),
                          ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 0.3.h),
                              Text(
                                '${item.quantity} x \$${item.price.toStringAsFixed(2)}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '\$${(item.price * item.quantity).toStringAsFixed(2)}',
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (!isLast)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 1.5.h),
                        child: Divider(
                          color: AppColors.muted.withOpacity(0.18),
                        ),
                      ),
                  ],
                );
              }),
            ],
          ),
        ),
        SizedBox(height: 2.h),
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: _cardDecoration(context, radius: 24),
          child: Column(
            children: [
              _buildSummaryLine(
                l10n.cartSubtotal,
                '\$${_subtotal.toStringAsFixed(2)}',
                textTheme,
              ),
              SizedBox(height: 1.4.h),
              _buildSummaryLine(
                l10n.cartDeliveryFee,
                '\$${_deliveryFee.toStringAsFixed(2)}',
                textTheme,
              ),
              SizedBox(height: 1.4.h),
              Divider(color: AppColors.muted.withOpacity(0.18)),
              SizedBox(height: 1.4.h),
              _buildSummaryLine(
                l10n.checkoutTotalAmount,
                '\$${_total.toStringAsFixed(2)}',
                textTheme,
                isBold: true,
              ),
            ],
          ),
        ),
        SizedBox(height: 2.h),
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: _cardDecoration(context, radius: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.checkoutDeliveryTo,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 1.5.h),
              Text(
                _customerName,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 0.6.h),
              Text(
                _formattedAddress(l10n),
                style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        ),
        SizedBox(height: 2.h),
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: _cardDecoration(context, radius: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.checkoutPaymentMethod,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                _paymentTitle(l10n),
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    required TextTheme textTheme,
    int valueMaxLines = 2,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.5.w),
      decoration: BoxDecoration(
        color: isDark
            ? theme.scaffoldBackgroundColor
            : AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.muted.withOpacity(0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 5.5.w),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                ),
                SizedBox(height: 0.3.h),
                Text(
                  value,
                  maxLines: valueMaxLines,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryLine(
    String label,
    String value,
    TextTheme textTheme, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: textTheme.bodyLarge?.copyWith(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: isBold ? AppColors.primary : null,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, TextTheme textTheme) {
    final isLastStep = _step == _CheckoutStep.confirm;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary, width: 1.2),
              padding: EdgeInsets.symmetric(vertical: 2.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: _goBack,
            child: Text(AppLocalizations.of(context)!.checkoutBack),
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: EdgeInsets.symmetric(vertical: 2.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: _isSubmitting
                ? null
                : (isLastStep ? _placeOrder : _goNext),
            child: Text(
              _isSubmitting
                  ? AppLocalizations.of(context)!.checkoutPlacingOrder
                  : (isLastStep
                        ? AppLocalizations.of(context)!.checkoutPlaceOrderNow
                        : AppLocalizations.of(context)!.checkoutNext),
              style: textTheme.bodyLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Helper: Card decoration (bordered in light, shadow-only in dark) ────
  BoxDecoration _cardDecoration(BuildContext context, {double radius = 20}) {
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
}
