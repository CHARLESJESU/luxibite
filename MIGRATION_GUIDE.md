# Migration Example: Before and After

## Scenario: Login Screen with Logo

### ❌ BEFORE (Manual String Paths)

#### lib/core/constants/image_paths.dart
```dart
class ImagePaths {
  static const String logo = 'assets/loginpage/logo.png';
  static const String background = 'assets/loginpage/background.jpg';
  static const String googleIcon = 'assets/loginpage/google_icon.png';
}
```

#### lib/screens/login_screen.dart
```dart
import 'package:flutter/material.dart';
import '../core/constants/image_paths.dart';

class LoginScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(ImagePaths.background), // String path
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            // Logo
            Image.asset(
              ImagePaths.logo, // String path - prone to typos
              width: 200,
              height: 200,
            ),
            
            // Google Sign In Button
            ElevatedButton(
              onPressed: () {},
              child: Row(
                children: [
                  Image.asset(
                    ImagePaths.googleIcon, // String path
                    width: 24,
                    height: 24,
                  ),
                  Text('Sign in with Google'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**Problems:**
- ❌ Manual maintenance of image_paths.dart
- ❌ No compile-time checking
- ❌ Typos cause runtime errors
- ❌ No auto-completion
- ❌ Hard to refactor

---

### ✅ AFTER (FlutterGen Auto-generated)

#### lib/core/constants/image_paths.dart
```dart
// This file is now DEPRECATED
// See FLUTTER_GEN_GUIDE.md for migration guide
```

#### lib/screens/login_screen.dart
```dart
import 'package:flutter/material.dart';
import 'package:myfutureapp/gen/assets.gen.dart'; // Import generated assets

class LoginScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: Assets.loginpage.background.provider(), // Type-safe!
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            // Logo - with helper method
            Assets.loginpage.logo.image(
              width: 200,
              height: 200,
            ),
            
            // Google Sign In Button
            ElevatedButton(
              onPressed: () {},
              child: Row(
                children: [
                  Assets.loginpage.googleIcon.image(
                    width: 24,
                    height: 24,
                  ),
                  Text('Sign in with Google'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**Benefits:**
- ✅ No manual file maintenance
- ✅ Compile-time type checking
- ✅ IDE auto-completion
- ✅ Impossible to have typos
- ✅ Easy refactoring
- ✅ Automatically updates when assets change

---

## Step-by-Step Migration Process

### Step 1: Setup (One-time)
```bash
# Already done in your project!
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### Step 2: Find and Replace in Your Code

**Find:**
```dart
import '../core/constants/image_paths.dart';
```

**Replace with:**
```dart
import 'package:myfutureapp/gen/assets.gen.dart';
```

### Step 3: Update Image References

**Pattern 1: Simple Image.asset()**

Find:
```dart
Image.asset(ImagePaths.logo)
```

Replace with:
```dart
Assets.loginpage.logo.image()
```

**Pattern 2: Image.asset() with properties**

Find:
```dart
Image.asset(
  ImagePaths.logo,
  width: 100,
  height: 100,
)
```

Replace with:
```dart
Assets.loginpage.logo.image(
  width: 100,
  height: 100,
)
```

**Pattern 3: AssetImage()**

Find:
```dart
AssetImage(ImagePaths.background)
```

Replace with:
```dart
Assets.loginpage.background.provider()
```

**Pattern 4: Just need the path string**

Find:
```dart
ImagePaths.logo
```

Replace with:
```dart
Assets.loginpage.logo.path
```

### Step 4: Remove Old File
Once all references are migrated, you can delete:
- `lib/core/constants/image_paths.dart`

---

## Common Patterns Conversion Table

| Old Way | New Way |
|---------|---------|
| `ImagePaths.logo` | `Assets.loginpage.logo.path` |
| `Image.asset(ImagePaths.logo)` | `Assets.loginpage.logo.image()` |
| `AssetImage(ImagePaths.logo)` | `Assets.loginpage.logo.provider()` |
| `'assets/images/icon.png'` | `Assets.images.icon.path` |

---

## Adding New Assets Workflow

### Old Way (Manual)
1. Add image to assets folder
2. Update pubspec.yaml
3. **Manually add to image_paths.dart** ⚠️
4. Use in code

### New Way (Automatic)
1. Add image to assets folder
2. Update pubspec.yaml
3. Run: `dart run build_runner build --delete-conflicting-outputs`
4. Use in code - **auto-completion shows new asset!** ✨

---

## Real Example: Adding a New Icon

### 1. Add file
```
assets/
└── icons/
    └── notification.png  ← New file
```

### 2. Update pubspec.yaml
```yaml
flutter:
  assets:
    - assets/icons/
```

### 3. Generate code
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Use immediately
```dart
Assets.icons.notification.image(width: 24, height: 24)
```

**That's it!** No manual file editing needed. 🎉

---

## Tips

💡 **Use watch mode during development:**
```bash
dart run build_runner watch --delete-conflicting-outputs
```
This automatically regenerates code when you add/remove assets!

💡 **Organize assets by feature:**
```
assets/
├── auth/
│   ├── logo.png
│   └── background.jpg
├── home/
│   ├── banner.png
│   └── icon.png
└── profile/
    └── avatar.png
```

Then use:
```dart
Assets.auth.logo.image()
Assets.home.banner.image()
Assets.profile.avatar.image()
```
