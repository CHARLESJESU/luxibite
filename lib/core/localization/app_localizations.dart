import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale;
  late Map<String, String> _localizedStrings;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Future<bool> load() async {
    // Load the language JSON file from the "lib/core/localization" folder
    String jsonString = await rootBundle.loadString(
      'lib/core/localization/${locale.languageCode}.json',
    );
    Map<String, dynamic> jsonMap = json.decode(jsonString);

    _localizedStrings = jsonMap.map((key, value) {
      return MapEntry(key, value.toString());
    });

    return true;
  }

  // Getters for keys
  String get appTitle => _localizedStrings['appTitle'] ?? '';
  String get appSubtitle => _localizedStrings['appSubtitle'] ?? '';
  String get usernameLabel => _localizedStrings['usernameLabel'] ?? '';
  String get usernameHint => _localizedStrings['usernameHint'] ?? '';
  String get passwordLabel => _localizedStrings['passwordLabel'] ?? '';
  String get passwordHint => _localizedStrings['passwordHint'] ?? '';
  String get signIn => _localizedStrings['signIn'] ?? '';
  String get forgotPassword => _localizedStrings['forgotPassword'] ?? '';
  String get noAccount => _localizedStrings['noAccount'] ?? '';
  String get signUp => _localizedStrings['signUp'] ?? '';
  String get signUpTitle => _localizedStrings['signUpTitle'] ?? '';
  String get signUpSubtitle => _localizedStrings['signUpSubtitle'] ?? '';
  String get fullNameLabel => _localizedStrings['fullNameLabel'] ?? '';
  String get fullNameHint => _localizedStrings['fullNameHint'] ?? '';
  String get contactNumberLabel =>
      _localizedStrings['contactNumberLabel'] ?? '';
  String get contactNumberHint => _localizedStrings['contactNumberHint'] ?? '';
  String get addressLabel => _localizedStrings['addressLabel'] ?? '';
  String get addressHint => _localizedStrings['addressHint'] ?? '';
  String get createPasswordLabel =>
      _localizedStrings['createPasswordLabel'] ?? '';
  String get confirmPasswordLabel =>
      _localizedStrings['confirmPasswordLabel'] ?? '';
  String get confirmPasswordHint =>
      _localizedStrings['confirmPasswordHint'] ?? '';
  String get passwordsDoNotMatch =>
      _localizedStrings['passwordsDoNotMatch'] ?? '';
  String get alreadyHaveAccount =>
      _localizedStrings['alreadyHaveAccount'] ?? '';
  String get login => _localizedStrings['login'] ?? '';
  String get forgotPasswordTitle =>
      _localizedStrings['forgotPasswordTitle'] ?? '';
  String get forgotPasswordSubtitle =>
      _localizedStrings['forgotPasswordSubtitle'] ?? '';
  String get emailOrUsernameLabel =>
      _localizedStrings['emailOrUsernameLabel'] ?? '';
  String get emailOrUsernameHint =>
      _localizedStrings['emailOrUsernameHint'] ?? '';
  String get sendResetLink => _localizedStrings['sendResetLink'] ?? '';

  // Generic getter
  String translate(String key) {
    return _localizedStrings[key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    // Include all your supported language codes here
    return ['en', 'hi', 'ta'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
