# FlutterGen Setup Guide

## Overview
This project is configured to use `flutter_gen` with `build_runner` to automatically generate type-safe code for your assets. This means you no longer need to manually maintain string paths for your images!

## How It Works

### 1. Adding Images to Assets
Simply add your images to the `assets` folder. For example:
- `assets/images/my_image.png`
- `assets/icons/home_icon.svg`
- `assets/loginpage/logo.png`

### 2. Update pubspec.yaml
Make sure your assets are declared in `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/images/
    - assets/icons/
    - assets/loginpage/
```

### 3. Generate Code
Run the following command to generate the code:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Or for watch mode (automatically regenerates when files change):

```bash
dart run build_runner watch --delete-conflicting-outputs
```

### 4. Use Generated Assets in Your Code

Instead of using string paths like this:
```dart
// ❌ Old way - error prone
Image.asset('assets/loginpage/logo.png')
```

Use the generated code like this:
```dart
// ✅ New way - type safe!
import 'package:myfutureapp/gen/assets.gen.dart';

// Method 1: Using the .image() helper
Assets.loginpage.logo.image(
  width: 100,
  height: 100,
)

// Method 2: Using the .path property
Image.asset(Assets.loginpage.logo.path)

// Method 3: Direct widget access
Assets.loginpage.logo.image()
```

## Examples

### Example 1: Basic Image Usage
```dart
import 'package:myfutureapp/gen/assets.gen.dart';

class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Assets.loginpage.logo.image(
      width: 200,
      height: 200,
      fit: BoxFit.cover,
    );
  }
}
```

### Example 2: Using in a Container
```dart
Container(
  decoration: BoxDecoration(
    image: DecorationImage(
      image: Assets.loginpage.logo.provider(),
      fit: BoxFit.cover,
    ),
  ),
)
```

### Example 3: Getting the Path
```dart
String logoPath = Assets.loginpage.logo.path;
// Returns: 'assets/loginpage/logo.png'
```

## Folder Structure

When you add images to different folders, they will be organized in the generated code:

```
assets/
├── images/
│   ├── banner.png          → Assets.images.banner
│   └── background.jpg      → Assets.images.background
├── icons/
│   ├── home.png           → Assets.icons.home
│   └── profile.png        → Assets.icons.profile
└── loginpage/
    └── logo.png           → Assets.loginpage.logo
```

## Benefits

1. **Type Safety**: Compile-time errors if you reference a non-existent asset
2. **Auto-completion**: Your IDE will suggest available assets
3. **Refactoring**: Renaming assets is easier and safer
4. **No String Typos**: No more runtime errors from typo in asset paths
5. **Automatic Updates**: When you add/remove assets and run build_runner, the code updates automatically

## Configuration Files

### pubspec.yaml
Contains the flutter_gen configuration:
```yaml
flutter_gen:
  output: lib/gen/
  line_length: 80
  integrations:
    flutter_svg: false  # Set to true if using SVG
    rive: false         # Set to true if using Rive
    lottie: false       # Set to true if using Lottie
```

### build.yaml
Contains build_runner configuration for flutter_gen.

## Common Commands

```bash
# Install dependencies
flutter pub get

# Generate code once
dart run build_runner build --delete-conflicting-outputs

# Watch for changes and auto-generate
dart run build_runner watch --delete-conflicting-outputs

# Clean generated files
dart run build_runner clean
```

## Workflow

1. Add image to `assets/` folder
2. Update `pubspec.yaml` to include the asset path
3. Run `dart run build_runner build --delete-conflicting-outputs`
4. Import `package:myfutureapp/gen/assets.gen.dart` in your Dart file
5. Use `Assets.folder.filename` to access your asset

## Advanced Features

### SVG Support
If you want to use SVG images, add `flutter_svg` dependency and update configuration:

```yaml
dependencies:
  flutter_svg: ^2.0.0

flutter_gen:
  integrations:
    flutter_svg: true
```

Then use:
```dart
Assets.icons.logo.svg(
  width: 100,
  height: 100,
)
```

### Lottie Animations
For Lottie animations:

```yaml
dependencies:
  lottie: ^3.0.0

flutter_gen:
  integrations:
    lottie: true
```

Then use:
```dart
Assets.animations.loading.lottie()
```

## Troubleshooting

### Code not generating?
- Make sure you've run `flutter pub get`
- Check that your assets are declared in `pubspec.yaml`
- Run `dart run build_runner clean` then `dart run build_runner build --delete-conflicting-outputs`

### Import errors?
- Make sure to import: `import 'package:myfutureapp/gen/assets.gen.dart';`
- The generated file is at `lib/gen/assets.gen.dart`

### Assets not showing up?
- Verify the asset path in `pubspec.yaml` matches your folder structure
- Re-run the build_runner command after adding new assets
