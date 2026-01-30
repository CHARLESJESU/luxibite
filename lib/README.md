# `lib` Folder — Structure & Purpose

This README documents the `lib` folder structure and the purpose of each folder/file. It is intended as a quick reference for developers working on this Flutter app.

Project tree (relevant files/folders inside `lib`):

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   │   ├── app_strings.dart
│   │   ├── image_paths.dart
│   │   └── app_colors.dart
│   ├── localization/
│   │   ├── app_localizations.dart
│   │   ├── en.json
│   │   └── hi.json
│   ├── services/
│   │   ├── api_service.dart
│   │   ├── auth_service.dart
│   │   └── storage_service.dart
│   ├── styles/
│   │   ├── app_theme.dart
│   │   └── text_styles.dart
│   ├── utils/
│   │   ├── toast_util.dart
│   │   ├── validators.dart
│   │   └── helpers.dart
│   └── providers/
│       └── global_providers.dart
├── features/
│   ├── auth/
│   │   ├── auth_screen.dart
│   │   ├── auth_controller.dart
│   │   ├── auth_state.dart
│   │   └── auth_repository.dart
│   ├── home/
│   ├── restaurant/
│   └── order/
├── routes/
│   └── app_routes.dart
└── widgets/
    ├── custom_button.dart
    └── custom_textfield.dart
```

**Top-level files**
- `main.dart`: App entrypoint — boots Flutter, sets up providers and runs the app.
- `app.dart`: Root app widget — configures theme, localization delegates, and top-level routing.

**core/** — Global app-wide utilities and shared resources
- `constants/`: Centralized constants used across the app.
  - `app_strings.dart`: Static text keys and app-level copy.
  - `image_paths.dart`: Asset/image path constants.
  - `app_colors.dart`: Central color palette used by themes and widgets.
- `localization/`: Localization helpers and resource files.
  - `app_localizations.dart`: Localization loader/provider and helper methods.
  - `en.json`, `hi.json`: Locale JSON resources (English, Hindi).
- `services/`: Platform/infra services (API, auth, persistence).
  - `api_service.dart`: HTTP client and API helpers.
  - `auth_service.dart`: Authentication-related service methods.
  - `storage_service.dart`: Local persistence (secure storage, shared prefs).
- `styles/`: Theme and typography definitions.
  - `app_theme.dart`: ThemeData definitions for light/dark mode.
  - `text_styles.dart`: Reusable TextStyle presets.
- `utils/`: Small helper utilities.
  - `toast_util.dart`: Lightweight toast/snackbar helpers.
  - `validators.dart`: Form validators (email, password, etc.).
  - `helpers.dart`: Misc helper functions.
- `providers/`: Global Riverpod providers used across features.
  - `global_providers.dart`: App-level provider registry (e.g., auth, settings).

**features/** — Feature-first organization: UI + logic per feature (Riverpod)
- Each feature folder (e.g., `auth`, `home`, `restaurant`, `order`) contains:
  - `<feature>_screen.dart`: The UI view for the feature.
  - `<feature>_controller.dart`: Riverpod controller / notifier handling business logic.
  - `<feature>_state.dart`: State classes or state definitions used by the controller.
  - `<feature>_repository.dart` (when present): Data access for the feature (API/local).

**routes/**
- `app_routes.dart`: Centralized route names and route generation (Navigator 1.0/2.0 setup).

**widgets/** — Reusable small UI components
- `custom_button.dart`, `custom_textfield.dart`: App-styled reusable widgets.

Notes / Conventions
- Feature-first approach (each feature self-contained) makes scaling and testing easier.
- Use files under `core/` for anything shared across features.
- Keep UI code in `*_screen.dart`, business logic in `*_controller.dart`, and side-effecting I/O in `*_repository.dart` or `core/services`.
- Use `global_providers.dart` to register top-level Riverpod providers and shared singletons.

If you want, I can:
- Expand this README with examples for adding a new feature.
- Add TODOs for missing implementations.
- Generate starter boilerplate (imports, stubs) for each file.

