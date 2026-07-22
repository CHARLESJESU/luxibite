import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import 'profile_controller.dart';

class PersonalInfoScreen extends ConsumerStatefulWidget {
  const PersonalInfoScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PersonalInfoScreen> createState() =>
      _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends ConsumerState<PersonalInfoScreen> {
  bool _saving = false;

  Future<void> _editAddress(BuildContext context, address) async {
    final l10n = AppLocalizations.of(context)!;
    final buildingCtrl =
        TextEditingController(text: address?.buildingNameAndStreet ?? '');
    final areaCtrl = TextEditingController(text: address?.area ?? '');
    final cityCtrl = TextEditingController(text: address?.city ?? '');
    final stateCtrl = TextEditingController(text: address?.state ?? '');
    final countryCtrl = TextEditingController(text: address?.country ?? '');
    final pincodeCtrl = TextEditingController(text: address?.pincode ?? '');

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.profileAddress),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: buildingCtrl,
                decoration: const InputDecoration(labelText: 'Building / Street'),
              ),
              TextField(
                controller: areaCtrl,
                decoration: const InputDecoration(labelText: 'Area'),
              ),
              TextField(
                controller: cityCtrl,
                decoration: const InputDecoration(labelText: 'City'),
              ),
              TextField(
                controller: stateCtrl,
                decoration: const InputDecoration(labelText: 'State'),
              ),
              TextField(
                controller: countryCtrl,
                decoration: const InputDecoration(labelText: 'Country'),
              ),
              TextField(
                controller: pincodeCtrl,
                decoration: const InputDecoration(labelText: 'Pincode'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.homeCancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != true || !mounted) return;

    setState(() => _saving = true);
    final ok = await ref.read(profileControllerProvider.notifier).updateAddress(
          buildingNameandstreet: buildingCtrl.text.trim(),
          area: areaCtrl.text.trim(),
          city: cityCtrl.text.trim(),
          state: stateCtrl.text.trim(),
          country: countryCtrl.text.trim(),
          pincode: pincodeCtrl.text.trim(),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Address updated' : 'Address update failed')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;
    final profile = ref.watch(profileControllerProvider).profile;
    final isDark = theme.brightness == Brightness.dark;

    final name = profile?.username ?? '';
    final email = profile?.useremail ?? '';
    final phone = profile?.phoneNumber ?? '';
    final address = profile?.address;
    final addressText = address != null
        ? '${address.buildingNameAndStreet}, ${address.area}, ${address.city}, '
              '${address.state}, ${address.country} - ${address.pincode}'
        : l10n.profileNoAddress;

    BoxDecoration cardDecoration({double radius = 18}) => BoxDecoration(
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

    Widget infoTile(IconData icon, String label, String value, {VoidCallback? onTap}) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.only(bottom: 2.h),
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.8.h),
          decoration: cardDecoration(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary, size: 5.w),
              ),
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
                    SizedBox(height: 0.5.h),
                    Text(
                      value.isEmpty ? '—' : value,
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(Icons.edit_outlined, color: AppColors.muted, size: 4.5.w),
            ],
          ),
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
          l10n.profilePersonalInfo,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(5.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            infoTile(Icons.person_outline, l10n.profileName, name),
            infoTile(Icons.email_outlined, l10n.profileEmail, email),
            infoTile(Icons.phone_outlined, l10n.profilePhone, phone),
            infoTile(
              Icons.location_on_outlined,
              l10n.profileAddress,
              addressText,
              onTap: _saving ? null : () => _editAddress(context, address),
            ),
            if (_saving) ...[
              SizedBox(height: 2.h),
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );
  }
}
