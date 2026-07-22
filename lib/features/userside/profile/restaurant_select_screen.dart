import '../../../core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/logger.dart';
import '../../../core/widgets/app_loader.dart';

class RestaurantSelectScreen extends ConsumerStatefulWidget {
  const RestaurantSelectScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<RestaurantSelectScreen> createState() =>
      _RestaurantSelectScreenState();
}

class _RestaurantSelectScreenState
    extends ConsumerState<RestaurantSelectScreen> {
  List<dynamic> _all = [];
  List<dynamic> _filtered = [];
  bool _loading = true;
  String? _errorMessage;
  bool _linking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final api = ref.read(apiServiceProvider);
      final resp = await api.getAdminRestaurantDetails();
      final data = resp.data?['responseData'] ?? resp.data;
      if (data is List) {
        _all = data;
        _filtered = List.from(_all);
      }
    } catch (e) {
      appLogger.e('Error loading restaurants', error: e);
      if (mounted) {
        _errorMessage = AppLocalizations.of(context)!.restNoFound;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  void _onSearch(String q) {
    final query = q.toLowerCase();
    setState(() {
      _filtered = _all.where((r) {
        final name = (r['restaurantName'] ?? '').toString().toLowerCase();
        final city = (r['address']?['city'] ?? '').toString().toLowerCase();
        return name.contains(query) || city.contains(query);
      }).toList();
    });
  }

  Future<void> _select(Map<String, dynamic> r) async {
    if (_linking) return;
    setState(() => _linking = true);
    try {
      final storage = ref.read(storageServiceProvider);
      final map = await storage.get() ?? <String, dynamic>{};
      final code = r['restaurantCode']?.toString() ?? '';
      map['linkedrestaurantcode'] = code;
      await storage.save(map);

      // update server-side
      try {
        final userCode = await storage.getUserCode();
        if (userCode != null && userCode.isNotEmpty) {
          final api = ref.read(apiServiceProvider);
          await api.updateLinkedRestaurantCode(
            userCode: userCode,
            restaurantCode: code,
          );
        }
      } catch (e) {
        appLogger.e('Error linking restaurant on server', error: e);
      }

      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _linking = false);
    }
  }

  // ── Helper: Card decoration (bordered in light, shadow-only in dark) ────
  BoxDecoration _cardDecoration(BuildContext context, {double radius = 16}) {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        title: Text(
          l10n.restSelectTitle,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Stack(children: [
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: _loading
            ? const AppLoader()
            : Column(
                children: [
                  Container(
                    decoration: _cardDecoration(context, radius: 12),
                    child: TextField(
                      style: textTheme.bodyMedium,
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColors.muted,
                        ),
                        hintText: l10n.restSearchHint,
                        hintStyle: textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 1.8.h,
                        ),
                      ),
                      onChanged: _onSearch,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  if (_errorMessage != null)
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: AppColors.muted,
                              size: 10.w,
                            ),
                            SizedBox(height: 1.h),
                            Text(_errorMessage!, style: textTheme.bodyLarge),
                          ],
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: _filtered.isEmpty
                          ? Center(
                              child: Text(
                                l10n.restNoFound,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                            )
                          : Container(
                              decoration: _cardDecoration(context),
                              clipBehavior: Clip.antiAlias,
                              child: ListView.separated(
                                itemCount: _filtered.length,
                                separatorBuilder: (_, __) => Divider(
                                  height: 1,
                                  color: isDark
                                      ? Colors.white12
                                      : AppColors.borderLight,
                                ),
                                itemBuilder: (context, index) {
                                  final r =
                                      _filtered[index] as Map<String, dynamic>;
                                  final addr = r['address'] ?? {};
                                  final city = addr['city'] ?? '';
                                  return ListTile(
                                    leading: Container(
                                      padding: EdgeInsets.all(2.w),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withOpacity(
                                          0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          10,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.restaurant_outlined,
                                        color: AppColors.primary,
                                        size: 5.w,
                                      ),
                                    ),
                                    title: Text(
                                      r['restaurantName'] ?? '',
                                      style: textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '$city · ${r['restaurantType'] ?? ''}',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.muted,
                                      ),
                                    ),
                                    trailing: Icon(
                                      Icons.arrow_forward_ios,
                                      color: AppColors.muted,
                                      size: 3.5.w,
                                    ),
                                    onTap: _linking ? null : () => _select(r),
                                  );
                                },
                              ),
                            ),
                    ),
                ],
              ),
      ),
      if (_linking)
        Container(
          color: Colors.black.withOpacity(0.25),
          child: const Center(child: CircularProgressIndicator()),
        ),
      ]),
    );
  }
}
