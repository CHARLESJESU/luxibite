# Project Structure — myfutureapp ("Savor the Moment")

> **Framework:** Flutter / Dart  
> **Backend Base URL:** `https://myfuture-dotnet.fly.dev`  
> **Version:** 1.0.0+1 (SDK ^3.10.4)

---

## 1. Folder Tree

```
myfutureapp/
├── lib/
│   ├── main.dart                     # Entry point
│   ├── app.dart                      # Root widget (MaterialApp.router + ProviderScope)
│   ├── core/                         # Shared, feature-agnostic infrastructure
│   │   ├── constants/
│   │   │   ├── app_colors.dart       # Centralized color palette
│   │   │   ├── app_strings.dart      # Commented-out legacy strings (replaced by localization)
│   │   │   └── image_paths.dart      # Static asset path constants
│   │   ├── localization/
│   │   │   ├── app_localizations.dart # Custom localization delegate & ARB-style lookup
│   │   │   ├── en.json               # English translations
│   │   │   ├── hi.json               # Hindi translations
│   │   │   └── ta.json               # Tamil translations
│   │   ├── providers/
│   │   │   ├── global_providers.dart # (empty / reserved)
│   │   │   └── locale_provider.dart  # Riverpod NotifierProvider for app locale
│   │   ├── services/
│   │   │   ├── auth_service.dart     # HTTP calls for auth endpoints (Dio)
│   │   │   ├── storage_service.dart  # FlutterSecureStorage wrapper (save/get/delete)
│   │   │   └── featureapiconnection/
│   │   │       ├── api_url.dart      # All endpoint URL constants & builders
│   │   │       └── api_service.dart  # HTTP calls for feature endpoints (Dio)
│   │   ├── styles/
│   │   │   ├── app_theme.dart        # ThemeData (light + dark) + ThemeNotifier provider
│   │   │   ├── text_styles.dart      # Shared TextStyle definitions
│   │   │   ├── toastification.dart   # AppToast helper (success/failure/info)
│   │   │   └── logger.dart           # Global Logger instance (PrettyPrinter)
│   │   └── utils/
│   │       ├── helpers.dart          # (reserved / empty)
│   │       ├── toast_util.dart       # (reserved / empty)
│   │       └── validators.dart       # (reserved / empty)
│   ├── routes/
│   │   └── app_routes.dart           # GoRouter configuration (all named routes)
│   ├── widgets/
│   │   ├── custom_button.dart        # (reserved / empty)
│   │   ├── custom_textfield.dart     # (reserved / empty)
│   │   └── bottom_navigation/
│   │       ├── user_bottom_nav.dart  # BottomNavShell for user (4 tabs)
│   │       └── admin_bottom_nav.dart # AdminBottomNavShell (3 tabs)
│   ├── gen/                          # Auto-generated asset references (flutter_gen_runner)
│   └── features/
│       ├── splash/
│       │   └── splash_screen.dart
│       ├── auth/
│       │   ├── auth_screen.dart
│       │   ├── sign_up_screen.dart
│       │   ├── admin_sign_up_screen.dart
│       │   ├── forgot_password_screen.dart
│       │   ├── verify_otp_screen.dart
│       │   ├── reset_password_screen.dart
│       │   ├── auth_controller.dart
│       │   ├── auth_repository.dart
│       │   ├── auth_state.dart
│       │   ├── models/
│       │   └── widgets/
│       ├── userside/
│       │   ├── home/
│       │   │   ├── home_screen.dart
│       │   │   ├── home_controller.dart
│       │   │   ├── home_state.dart
│       │   │   ├── user_chat_controller.dart
│       │   │   ├── models/
│       │   │   └── widgets/
│       │   ├── menu/
│       │   │   ├── menu_screen.dart
│       │   │   ├── menu_controller.dart
│       │   │   ├── menu_state.dart
│       │   │   └── models/
│       │   ├── cart/
│       │   │   ├── cart_screen.dart
│       │   │   └── checkout_screen.dart
│       │   ├── order/
│       │   │   ├── order_screen.dart
│       │   │   ├── order_controller.dart
│       │   │   ├── order_repository.dart
│       │   │   └── order_state.dart
│       │   ├── order_history/
│       │   │   ├── order_history_screen.dart
│       │   │   ├── order_history_controller.dart
│       │   │   ├── order_history_state.dart
│       │   │   ├── models/
│       │   │   └── Order Detail/
│       │   ├── profile/
│       │   │   ├── profile_screen.dart
│       │   │   ├── profile_controller.dart
│       │   │   ├── profile_state.dart
│       │   │   ├── profile_model.dart
│       │   │   ├── personal_info_screen.dart
│       │   │   ├── restaurant_select_screen.dart
│       │   │   └── restaurant_detail_screen.dart
│       │   ├── restaurant/
│       │   │   ├── menu_screen.dart
│       │   │   ├── restaurant_screen.dart
│       │   │   ├── restaurant_controller.dart
│       │   │   ├── restaurant_repository.dart
│       │   │   └── restaurant_state.dart
│       │   └── settings/
│       │       └── settings_screen.dart
│       └── adminside/
│           ├── dashboard/
│           │   ├── dashboard_screen.dart
│           │   ├── dashboard_controller.dart
│           │   ├── dashboard_state.dart
│           │   ├── dashboard_model.dart
│           │   ├── admin_chat_screen.dart
│           │   ├── chat_controller.dart
│           │   ├── chat_model.dart
│           │   └── widgets/
│           ├── analytics/
│           │   ├── analytics_screen.dart
│           │   ├── analytics_controller.dart
│           │   └── analytics_state.dart
│           ├── orders/
│           │   ├── orders_screen.dart
│           │   ├── orders_controller.dart
│           │   ├── orders_state.dart
│           │   └── orders_model.dart
│           ├── users/
│           │   ├── users_screen.dart
│           │   ├── users_controller.dart
│           │   ├── users_state.dart
│           │   └── users_model.dart
│           ├── restaurant/
│           │   ├── admin_restaurant_select_screen.dart
│           │   └── register_restaurant_screen.dart
│           ├── profile/
│           │   └── admin_profile_screen.dart
│           └── widgets/
├── assets/
│   ├── animations/
│   ├── food/
│   └── loginpage/
├── Docs/
├── android/ ios/ web/ linux/ macos/ windows/
├── pubspec.yaml
├── build.yaml
└── analysis_options.yaml
```

---

## 2. Top-Level Folder Purposes

| Folder | Responsibility | What belongs here | What should NOT belong here | Dependencies |
|---|---|---|---|---|
| `lib/` | All Dart source code | Feature screens, services, models, routes | Generated files (use `lib/gen/`) | All packages |
| `lib/core/` | App-wide shared infrastructure | Colors, themes, localization, HTTP clients, storage | Feature-specific business logic or UI | `dio`, `flutter_secure_storage`, `logger`, `flutter_riverpod` |
| `lib/features/` | Feature modules (vertical slices) | Screens, controllers, states, repositories, models per feature | Core infrastructure, routing | `core/`, `widgets/` |
| `lib/routes/` | Navigation configuration | GoRouter setup, route definitions | Business logic, UI widgets | `go_router`, all screen classes |
| `lib/widgets/` | Globally reusable UI components | Bottom nav shells, shared buttons, text fields | Feature-specific widgets | `core/constants/` |
| `lib/gen/` | Auto-generated asset accessors | Output from `flutter_gen_runner` | Manually written code | `flutter_gen` |
| `assets/` | Static assets | Images, animations | Dart code | — |
| `Docs/` | Developer documentation | Markdown docs, build guides | Code files | — |

---

## 3. Important File Purposes

| File | Purpose |
|---|---|
| `lib/main.dart` | Entry point. Wraps `MyApp` in `DevicePreview` (disabled in release). |
| `lib/app.dart` | Root widget. Wraps with `ProviderScope`, `Sizer`, and `MaterialApp.router`. Watches `themeProvider` and `localeProvider`. |
| `lib/routes/app_routes.dart` | Defines all GoRouter routes. Initial location is `/` (SplashScreen). |
| `lib/core/services/featureapiconnection/api_url.dart` | Single source of truth for all API base URLs and endpoint builders. |
| `lib/core/services/featureapiconnection/api_service.dart` | Feature-level HTTP service using Dio. Handles all non-auth API calls. |
| `lib/core/services/auth_service.dart` | Auth-specific HTTP service: login, signup, forgot-password, verify-OTP, reset-password. |
| `lib/core/services/storage_service.dart` | Encrypted key-value store (FlutterSecureStorage). Stores `user_data` JSON (password excluded). |
| `lib/core/styles/app_theme.dart` | Light/dark ThemeData definitions. `ThemeNotifier` Riverpod provider. Default: Dark. |
| `lib/core/providers/locale_provider.dart` | `LocaleNotifier` Riverpod provider. Default: `en`. Supports `en`, `hi`, `ta`. |
| `lib/core/styles/logger.dart` | Global `appLogger` instance (Logger package, PrettyPrinter). All levels enabled. |
| `lib/core/localization/app_localizations.dart` | Custom localization delegate. Loads JSON files from `core/localization/`. |
| `lib/features/auth/auth_controller.dart` | Orchestrates login, signup, adminSignup, logout. Persists `responseData` to secure storage on success. |
| `lib/features/auth/auth_state.dart` | Sealed auth state: `AuthInitial`, `AuthLoading`, `AuthSuccess(data)`, `AuthFailure(message)`. |
| `lib/widgets/bottom_navigation/user_bottom_nav.dart` | `BottomNavShell` — tab host for Home, Menu, OrderHistory, Profile. |
| `lib/widgets/bottom_navigation/admin_bottom_nav.dart` | `AdminBottomNavShell` — tab host for Dashboard, Analytics, Orders. |

---

## 4. Startup Flow

```
main()
 └─ DevicePreview (debug only)
     └─ MyApp (StatelessWidget)
         └─ ProviderScope
             └─ _AppContent (ConsumerWidget)
                 ├─ watch(themeProvider)   → ThemeMode (default: dark)
                 ├─ watch(localeProvider)  → Locale (default: en)
                 └─ Sizer → MaterialApp.router
                     ├─ routerConfig: AppRoutes.router
                     ├─ localizationsDelegates: [AppLocalizations, Material, Widgets, Cupertino]
                     ├─ supportedLocales: [en, hi, ta]
                     └─ initialLocation: '/' → SplashScreen
```

---

## 5. Routing Flow

All routing is handled by **GoRouter** via `AppRoutes.router`.

| Route Path | Widget | Notes |
|---|---|---|
| `/` | `SplashScreen` | Initial route. Checks secure storage then navigates. |
| `/auth` | `AuthScreen` | Login page |
| `/signup` | `SignUpScreen` | User registration |
| `/admin-signup` | `AdminSignUpScreen` | Admin/restaurant-owner registration |
| `/forgot-password` | `ForgotPasswordScreen` | Step 1 of password reset |
| `/verify-otp` | `VerifyOtpScreen` | Receives `email` via `state.extra` |
| `/reset-password` | `ResetPasswordScreen` | Receives `email` via `state.extra` |
| `/home` | `BottomNavShell` | User app shell (4 tabs) |
| `/admin` | `AdminBottomNavShell` | Admin app shell (3 tabs) |
| `/admin/chat` | `AdminChatScreen` | Standalone admin AI chat |
| `/admin/users` | `AdminUsersScreen` | Linked users management |
| `/admin/profile` | `AdminProfileScreen` | Admin profile view |
| `/admin-restaurant-select` | `AdminRestaurantSelectScreen` | Receives `userCode` via `state.extra` |
| `/register-restaurant` | `RegisterRestaurantScreen` | Receives `userCode` via `state.extra` |
| `/settings` | `SettingsScreen` | Theme + Language + Storage |

**Navigation extras** are passed using GoRouter's `extra` parameter (typed `as String`).

---

## 6. State Management

The app uses **Flutter Riverpod** exclusively. Pattern: `NotifierProvider<ConcreteNotifier, StateClass>`

| Provider | Type | Scope |
|---|---|---|
| `authControllerProvider` | `NotifierProvider<AuthController, AuthState>` | Global |
| `themeProvider` | `NotifierProvider<ThemeNotifier, ThemeMode>` | Global |
| `localeProvider` | `NotifierProvider<LocaleNotifier, Locale>` | Global |
| `authServiceProvider` | `Provider<AuthService>` | Global |
| `storageServiceProvider` | `Provider<StorageService>` | Global |
| `apiServiceProvider` | `Provider<ApiService>` | Global |
| `homeControllerProvider` | `NotifierProvider<HomeController, HomeState>` | Feature |
| `menuControllerProvider` | `NotifierProvider<MenuController, MenuState>` | Feature |
| `orderHistoryControllerProvider` | `NotifierProvider<OrderHistoryController, OrderHistoryState>` | Feature |
| `profileControllerProvider` | `NotifierProvider<ProfileController, ProfileState>` | Feature |
| `dashboardControllerProvider` | `NotifierProvider<DashboardController, DashboardState>` | Feature |
| `analyticsControllerProvider` | `NotifierProvider<AnalyticsController, AnalyticsState>` | Feature |
| `ordersControllerProvider` | `NotifierProvider<OrdersController, OrdersState>` | Feature |
| `usersControllerProvider` | `NotifierProvider<UsersController, UsersState>` | Feature |
| `chatControllerProvider` | `NotifierProvider<ChatController, ChatState>` | Feature (admin chat) |
| `userChatControllerProvider` | `NotifierProvider<UserChatController, UserChatState>` | Feature (user chat) |

**Caching:** Home and Menu controllers use a `forceRefresh` flag to skip API calls if state already has data.

---

## 7. API Layer

Two separate Dio-based service classes handle all HTTP communication:

### AuthService (`lib/core/services/auth_service.dart`)
Handles authentication endpoints exclusively.

### ApiService (`lib/core/services/featureapiconnection/api_service.dart`)
Handles all feature/business endpoints.

> **No HTTP interceptors are configured.** Auth tokens are not injected — the backend validates by `userCode` in the URL path or request body. There is no Bearer token flow.

---

## 8. Authentication Flow

```
SplashScreen (on init)
  └─ storageService.get()
      ├─ null / empty  → context.go('/auth')
      ├─ isOwner + linkedCode exists → context.go('/admin')
      ├─ isOwner + no link           → context.go('/admin-restaurant-select', extra: userCode)
      └─ regular user                → context.go('/home')

Login (AuthScreen)
  └─ authController.login(email, password)
      └─ AuthRepository.login()
          └─ AuthService.loginUser() → POST /api/Myfuture/login
              ├─ 200 OK → storageService.save(responseData) → navigate by role
              └─ error  → AuthFailure → AppToast.failure()

Logout (any screen)
  └─ authController.logout()
      └─ storageService.delete() → state = AuthInitial
```

**Session storage key:** `user_data` (FlutterSecureStorage)
- Android: EncryptedSharedPreferences
- iOS: Keychain (`first_unlock_this_device`)
- Password is stripped before saving

---

## 9. Environment Configuration

There is **no `.env` or environment variable system**. The backend base URL is hardcoded in source code:

```dart
// lib/core/services/featureapiconnection/api_url.dart
static const String baseUrl = 'https://myfuture-dotnet.fly.dev';
```

`DevicePreview` is conditionally enabled:
```dart
DevicePreview(enabled: !kReleaseMode, ...)
```

---

## 10. Shared Components

### Auth Widgets (`lib/features/auth/widgets/`)
Barrel exported via `index.dart`. Used across all 6 auth screens:
- `AuthGradientHeader` — gradient header with icon, title, subtitle, optional back button
- `AuthInputField` — styled text input with label, prefix icon, hint
- `AuthPasswordField` — password input with show/hide toggle
- `AuthPrimaryButton` — loading-aware CTA button with optional icon
- `AuthFormSection` — column layout wrapper with configurable spacing

### Bottom Navigation Shells
- `BottomNavShell` — User: Home (index 0), Menu (1), Order History (2), Profile (3)
- `AdminBottomNavShell` — Admin: Dashboard (0), Analytics (1), Orders (2)

### Toast Notifications (`lib/core/styles/toastification.dart`)
- `AppToast.success(context, message)`
- `AppToast.failure(context, message)`
- `AppToast.info(context, message)`

---

## 11. Utilities

| File | Status | Purpose |
|---|---|---|
| `core/utils/helpers.dart` | Empty (reserved) | General utility functions |
| `core/utils/validators.dart` | Empty (reserved) | Form validation helpers |
| `core/utils/toast_util.dart` | Empty (reserved) | Toast utility |
| `core/styles/logger.dart` | Active | `appLogger` PrettyPrinter singleton |
| `core/styles/toastification.dart` | Active | `AppToast` wrapper for notifications |

Inline validation is currently done directly in `_handle*()` methods on screens.

---

## 12. Coding Conventions

| Convention | Detail |
|---|---|
| **State management** | `NotifierProvider` — immutable state + `copyWith` |
| **Controller pattern** | `class FooController extends Notifier<FooState>` |
| **Localization** | All strings via `AppLocalizations.of(context)!` — no hardcoded English strings in UI |
| **Responsive sizing** | `sizer` package: `5.w`, `2.h`, `12.sp` — no raw pixel values |
| **Theme** | `Theme.of(context)` — no hardcoded colors in widgets |
| **Navigation** | `context.go()` = replace, `context.push()` = stack, `context.pop()` = back |
| **Error display** | `AppToast.failure()` (user) + `appLogger.e()` (developer) |
| **Logging** | `appLogger.d/i/w/e()` in all controllers and services |
| **API parsing** | Defensive key fallback: `data['responseData'] ?? data['data'] ?? []` |
| **Null safety** | Full null safety; `?.toString()` used for dynamic API keys |
| **Asset paths** | String literals (pending migration to `lib/gen/` typed accessors) |
