import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import 'restaurant_select_screen.dart';

class RestaurantDetailScreen extends ConsumerStatefulWidget {
  const RestaurantDetailScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<RestaurantDetailScreen> createState() =>
      _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState
    extends ConsumerState<RestaurantDetailScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  bool _hasLinked = false;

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

    // Prefer server-side authoritative user details when available
    String? linked;
    try {
      final userCode = await storage.getUserCode();
      if (userCode != null && userCode.isNotEmpty) {
        final api = ref.read(apiServiceProvider);
        final userResp = await api.getUserDetails(userCode: userCode);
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
      // ignore: avoid_print
      print('getUserDetails error, falling back to local: $e');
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
          MaterialPageRoute(builder: (_) => const RestaurantSelectScreen()),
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
      // ignore: avoid_print
      print('Restaurant details load error: $e');
    }

    setState(() {
      _loading = false;
    });
  }

  Future<void> _unlink() async {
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
      // ignore: avoid_print
      print('Error unlinking on server: $e');
    }

    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.restDetailTitle),
      ),
      body: Padding(
        padding: EdgeInsets.all(4.w),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _hasLinked && _data != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _data?['restaurantName'] ?? '',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Type: ${_data?['restaurantType'] ?? ''}',
                    style: textTheme.bodyLarge,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Contact: ${_data?['restaurantcontactNumber'] ?? ''}',
                    style: textTheme.bodyLarge,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Opening: ${_data?['openingTime'] ?? ''} - Closing: ${_data?['closingTime'] ?? ''}',
                    style: textTheme.bodyLarge,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    l10n.restAddressLabel,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  _buildAddress(_data?['address']),
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _hasLinked
                              ? null
                              : () async {
                                  // Navigate to restaurant selection screen
                                  final res = await Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const RestaurantSelectScreen(),
                                    ),
                                  );

                                  if (res == true) {
                                    await _load();
                                  }
                                },
                          child: Text(
                            AppLocalizations.of(context)!.restLinkAnother,
                          ),
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                          ),
                          onPressed: _hasLinked ? _unlink : null,
                          child: Text(AppLocalizations.of(context)!.restUnlink),
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : Center(
                child: Text(
                  AppLocalizations.of(context)!.restNoLinked,
                  style: textTheme.bodyLarge,
                ),
              ),
      ),
    );
  }

  Widget _buildAddress(dynamic addr) {
    if (addr == null)
      return Text(
        AppLocalizations.of(context)!.restNoAddress,
        style: Theme.of(
          context,
        ).textTheme.bodyLarge?.copyWith(color: AppColors.muted),
      );
    final building = addr['buildingNameandstreet'] ?? '';
    final area = addr['area'] ?? '';
    final city = addr['city'] ?? '';
    final state = addr['state'] ?? '';
    final country = addr['country'] ?? '';
    final pincode = addr['pincode'] ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(building),
        SizedBox(height: 0.5.h),
        Text('$area, $city'),
        SizedBox(height: 0.5.h),
        Text('$state, $country - $pincode'),
      ],
    );
  }
}
