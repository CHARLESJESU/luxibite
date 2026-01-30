import 'package:flutter/material.dart';
import '../../core/localization/app_localizations.dart';

class LocalizationExample extends StatelessWidget {
  const LocalizationExample({super.key});

  @override
  Widget build(BuildContext context) {
    // Access localized strings using AppLocalizations.of(context)
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(localizations.appTitle)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(localizations.appSubtitle),
            const SizedBox(height: 20),
            TextField(
              decoration: InputDecoration(
                labelText: localizations.usernameLabel,
                hintText: localizations.usernameHint,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              decoration: InputDecoration(
                labelText: localizations.passwordLabel,
                hintText: localizations.passwordHint,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: () {}, child: Text(localizations.signIn)),
          ],
        ),
      ),
    );
  }
}
