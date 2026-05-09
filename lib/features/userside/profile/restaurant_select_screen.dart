import '../../../core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final api = ref.read(apiServiceProvider);
      final resp = await api.getAdminRestaurantDetails();
      final data = resp.data?['responseData'] ?? resp.data;
      if (data is List) {
        _all = data;
        _filtered = List.from(_all);
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error loading restaurants: $e');
    }
    setState(() => _loading = false);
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
      // ignore: avoid_print
      print('Error linking restaurant on server: $e');
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.restSelectTitle),
      ),
      body: Padding(
        padding: EdgeInsets.all(4.w),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: l10n.restSearchHint,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onChanged: _onSearch,
                  ),
                  SizedBox(height: 2.h),
                  Expanded(
                    child: _filtered.isEmpty
                        ? Center(
                            child: Text(
                              AppLocalizations.of(context)!.restNoFound,
                              style: theme.textTheme.bodyLarge,
                            ),
                          )
                        : ListView.separated(
                            itemCount: _filtered.length,
                            separatorBuilder: (_, __) =>
                                Divider(height: 1, color: Colors.grey[300]),
                            itemBuilder: (context, index) {
                              final r =
                                  _filtered[index] as Map<String, dynamic>;
                              final addr = r['address'] ?? {};
                              final city = addr['city'] ?? '';
                              return ListTile(
                                title: Text(r['restaurantName'] ?? ''),
                                subtitle: Text(
                                  '$city · ${r['restaurantType'] ?? ''}',
                                ),
                                onTap: () => _select(r),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
