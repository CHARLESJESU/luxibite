import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/styles/logger.dart';
import '../../../core/widgets/app_loader.dart';
import '../restaurant/admin_restaurant_select_screen.dart';

class AdminRestaurantDetailScreen extends ConsumerStatefulWidget {
  const AdminRestaurantDetailScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminRestaurantDetailScreen> createState() =>
      _AdminRestaurantDetailScreenState();
}

class _AdminRestaurantDetailScreenState
    extends ConsumerState<AdminRestaurantDetailScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  bool _hasLinked = false;
  String? _userCode;
  bool _isLinkingAnother = false;
  bool _isUnlinking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
    });
    final storage = ref.read(storageServiceProvider);
    final map = await storage.get();
    _userCode = await storage.getUserCode();

    // Prefer server-side authoritative user details when available
    String? linked;
    try {
      if (_userCode != null && _userCode!.isNotEmpty) {
        final api = ref.read(apiServiceProvider);
        final userResp = await api.getUserDetails(userCode: _userCode!);
        final userData = userResp.data?['responseData'] ?? userResp.data;
        if (userData is Map) {
          linked =
              (userData['linkedrestaurantcode'] ??
                      userData['linkedRestaurantCode'])
                  ?.toString();
        }
      }
    } catch (e) {
      // ignore server errors and fall back to local storage
      appLogger.w('getUserDetails error, falling back to local: $e');
    }

    // fallback to local storage if server didn't provide linked code
    linked ??=
        (map?['linkedrestaurantcode'] ?? map?['linkedRestaurantCode'] ?? '0')
            ?.toString() ??
        '0';

    // If no linked restaurant, navigate to selection screen
    final hasLinked =
        linked.isNotEmpty && linked != '0' && linked.toLowerCase() != 'null';
    if (!hasLinked) {
      setState(() {
        _loading = false;
        _hasLinked = false;
      });
      if (context.mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) =>
                AdminRestaurantSelectScreen(userCode: _userCode ?? ''),
          ),
        );
      }
      return;
    }

    _hasLinked = true;
    try {
      final api = ref.read(apiServiceProvider);
      final resp = await api.getRestaurantDetails(restaurantCode: linked);
      setState(() {
        _data = resp.data?['responseData'] ?? resp.data;
      });
    } catch (e) {
      appLogger.e('Restaurant details load error', error: e);
    }

    setState(() {
      _loading = false;
    });
  }

  Future<void> _linkAnother() async {
    setState(() => _isLinkingAnother = true);
    try {
      final res = await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AdminRestaurantSelectScreen(userCode: _userCode ?? ''),
        ),
      );
      if (res == true) {
        await _load();
      }
    } finally {
      if (mounted) setState(() => _isLinkingAnother = false);
    }
  }

  Future<void> _unlink() async {
    setState(() => _isUnlinking = true);
    try {
      final storage = ref.read(storageServiceProvider);
      final map = await storage.get() ?? <String, dynamic>{};
      map['linkedrestaurantcode'] = '0';
      await storage.save(map);

      // update server-side linked restaurant to null
      try {
        final userCode = await storage.getUserCode();
        if (userCode != null && userCode.isNotEmpty) {
          final api = ref.read(apiServiceProvider);
          await api.updateLinkedRestaurantCode(
            userCode: userCode,
            restaurantCode: null,
          );
        }
      } catch (e) {
        appLogger.e('Error unlinking on server', error: e);
      }

      await _load();
    } finally {
      if (mounted) setState(() => _isUnlinking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    BoxDecoration cardDecoration({double radius = 20}) => BoxDecoration(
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

    Widget detailRow(IconData icon, String label, String value) {
      return Padding(
        padding: EdgeInsets.only(bottom: 1.8.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary, size: 4.5.w),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 0.3.h),
                  Text(
                    value.isEmpty ? '—' : value,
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

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          l10n.restDetailTitle,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: _loading
          ? const AppLoader()
          : _hasLinked && _data != null
          ? SingleChildScrollView(
              padding: EdgeInsets.all(5.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(4.w),
                    decoration: cardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(3.w),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.storefront,
                                color: AppColors.primary,
                                size: 8.w,
                              ),
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: Text(
                                _data?['restaurantName'] ?? '',
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 3.h),
                        detailRow(
                          Icons.category_outlined,
                          l10n.restTypeLabel,
                          '${_data?['restaurantType'] ?? ''}',
                        ),
                        detailRow(
                          Icons.call_outlined,
                          l10n.restContactLabel,
                          '${_data?['restaurantcontactNumber'] ?? ''}',
                        ),
                        detailRow(
                          Icons.schedule_outlined,
                          l10n.restHoursLabel,
                          '${_data?['openingTime'] ?? ''} - ${_data?['closingTime'] ?? ''}',
                        ),
                        detailRow(
                          Icons.location_on_outlined,
                          l10n.restAddressLabel,
                          _addressText(_data?['address'], l10n),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 1.8.h),
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: (_isLinkingAnother || _isUnlinking) ? null : _linkAnother,
                          child: _isLinkingAnother
                              ? SizedBox(
                                  height: 2.h,
                                  width: 2.h,
                                  child: const CircularProgressIndicator(
                                    color: AppColors.primary,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  l10n.restLinkAnother,
                                  style: const TextStyle(color: AppColors.primary),
                                ),
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[400],
                            padding: EdgeInsets.symmetric(vertical: 1.8.h),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: (_isLinkingAnother || _isUnlinking) ? null : _unlink,
                          child: _isUnlinking
                              ? SizedBox(
                                  height: 2.h,
                                  width: 2.h,
                                  child: const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  l10n.restUnlink,
                                  style: const TextStyle(color: Colors.white),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.restNoLinked, style: textTheme.bodyLarge),
                  SizedBox(height: 2.h),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 1.8.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context)
                          .push(
                            MaterialPageRoute(
                              builder: (_) => AdminRestaurantSelectScreen(
                                userCode: _userCode ?? '',
                              ),
                            ),
                          )
                          .then((_) => _load());
                    },
                    child: Text(
                      l10n.restLinkAnother,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  String _addressText(dynamic addr, AppLocalizations l10n) {
    if (addr == null) return l10n.restNoAddress;
    final building = addr['buildingNameandstreet'] ?? '';
    final area = addr['area'] ?? '';
    final city = addr['city'] ?? '';
    final state = addr['state'] ?? '';
    final country = addr['country'] ?? '';
    final pincode = addr['pincode'] ?? '';
    return '$building, $area, $city, $state, $country - $pincode';
  }
}
