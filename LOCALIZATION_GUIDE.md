# Localization Setup Guide

## Overview
Localization support has been added to your project! You can now support multiple languages, starting with English.

## 📂 Files Created/Modified
1. **`lib/core/localization/app_localizations.dart`**: Contains the localization logic and English strings.
2. **`lib/app.dart`**: Configured `MaterialApp` with localization delegates.
3. **`pubspec.yaml`**: Added `flutter_localizations` dependency.

## 🚀 How to Use

### 1. Accessing Strings
Instead of using `AppStrings.appTitle`, use:

```dart
AppLocalizations.of(context)!.appTitle
```

### 2. Adding a New Language (e.g., Spanish)
1. Open `lib/core/localization/app_localizations.dart`.
2. Add the language code to `_localizedValues`:

```dart
static final Map<String, Map<String, String>> _localizedValues = {
  'en': {
    'appTitle': 'Savor the Moment',
    // ...
  },
  'es': {
    'appTitle': 'Saborea el Momento',
    // ...
  },
};
```

3. Update `isSupported` method:
```dart
@override
bool isSupported(Locale locale) => ['en', 'es'].contains(locale.languageCode);
```

4. Update `supportedLocales` in `lib/app.dart`:
```dart
supportedLocales: const [
  Locale('en', ''),
  Locale('es', ''),
],
```

### 3. Migrating `AppStrings`
To transition smoothly, you can update `AppStrings` to use the localized values (requires passing `context`):

**Before:**
```dart
Text(AppStrings.appTitle)
```

**After:**
```dart
Text(AppLocalizations.of(context)!.appTitle)
```

## 📝 Current Strings
All strings from `lib/core/constants/app_strings.dart` have been migrated to the localization system.
