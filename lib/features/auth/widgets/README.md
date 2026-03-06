# Auth Widgets

This directory contains reusable UI components for the authentication feature. These widgets are extracted from common patterns across auth screens to promote code reusability and consistent design.

## Components

### AuthGradientHeader
A styled gradient header with icon, title, and subtitle used across auth screens.
```dart
AuthGradientHeader(
  icon: Icons.lock_reset,
  title: 'Reset Password',
  subtitle: 'Enter your new password below',
)
```

### AuthInputField
A customizable input field with icon, label, and consistent theming.
```dart
AuthInputField(
  label: 'Email',
  hintText: 'Enter your email',
  prefixIcon: Icons.email_outlined,
  controller: _emailController,
  keyboardType: TextInputType.emailAddress,
)
```

### AuthPasswordField
A password input field with built-in visibility toggle functionality.
```dart
AuthPasswordField(
  label: 'Password',
  hintText: 'Enter your password',
  controller: _passwordController,
)
```

### AuthPrimaryButton
A styled primary action button with loading state support.
```dart
AuthPrimaryButton(
  text: 'Sign In',
  onPressed: _handleLogin,
  isLoading: _isLoading,
  icon: Icons.login, // optional
)
```

### AuthFormSection
A wrapper that provides consistent spacing and padding for form elements.
```dart
AuthFormSection(
  spacing: 3.0,
  children: [
    AuthInputField(...),
    AuthPasswordField(...),
    AuthPrimaryButton(...),
  ],
)
```

### AuthThemeControls
Theme and language toggle controls for the top-right corner.
```dart
AuthThemeControls()
```

### AuthBackButton
A custom back button for navigation.
```dart
AuthBackButton(
  onPressed: () => customBackAction(),
)
```

## Usage

Import all widgets at once using the barrel file:
```dart
import '../widgets/index.dart';
```

Or import specific widgets:
```dart
import '../widgets/auth_gradient_header.dart';
import '../widgets/auth_primary_button.dart';
```

## Design Principles

- **Consistency**: All widgets follow the app's design system and theming
- **Responsive**: Uses Sizer for consistent sizing across devices
- **Themeable**: Supports both light and dark themes
- **Accessible**: Includes proper contrast and touch targets
- **Reusable**: Parameterized to work in different contexts