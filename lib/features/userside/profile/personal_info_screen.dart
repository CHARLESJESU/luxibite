import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import 'profile_controller.dart';

class PersonalInfoScreen extends ConsumerWidget {
  const PersonalInfoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

    Widget infoTile(IconData icon, String label, String value) {
      return Container(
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
            infoTile(Icons.location_on_outlined, l10n.profileAddress, addressText),
          ],
        ),
      ),
    );
  }
}
