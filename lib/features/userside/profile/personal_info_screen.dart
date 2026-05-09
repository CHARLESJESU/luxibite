import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/storage_service.dart';
import 'profile_controller.dart';

class PersonalInfoScreen extends ConsumerWidget {
  const PersonalInfoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;
    final profile = ref.watch(profileControllerProvider).profile;

    final name = profile?.username ?? '';
    final email = profile?.useremail ?? '';
    final phone = profile?.phoneNumber ?? '';
    final address = profile?.address;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeProfile),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: navigate to edit personal info screen
            },
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.profileName, style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
            SizedBox(height: 1.h),
            Text(name, style: textTheme.bodyLarge),
            SizedBox(height: 2.h),
            Text(l10n.profileEmail, style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
            SizedBox(height: 1.h),
            Text(email, style: textTheme.bodyLarge),
            SizedBox(height: 2.h),
            Text(l10n.profilePhone, style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
            SizedBox(height: 1.h),
            Text(phone, style: textTheme.bodyLarge),
            SizedBox(height: 2.h),
            Text(l10n.profileAddress, style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
            SizedBox(height: 1.h),
            if (address != null) ...[
              Text(address.buildingNameAndStreet, style: textTheme.bodyLarge),
              SizedBox(height: 0.5.h),
              Text('${address.area}, ${address.city}', style: textTheme.bodyLarge),
              SizedBox(height: 0.5.h),
              Text('${address.state}, ${address.country} - ${address.pincode}', style: textTheme.bodyLarge),
            ] else
              Text(l10n.profileNoAddress, style: textTheme.bodyLarge?.copyWith(color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}
