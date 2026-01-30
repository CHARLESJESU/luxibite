# FlutterGen Quick Reference

## 🚀 Quick Start

### 1. Add Image to Assets
```
assets/
└── images/
    └── my_image.png
```

### 2. Update pubspec.yaml
```yaml
flutter:
  assets:
    - assets/images/
```

### 3. Generate Code
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Use in Code
```dart
import 'package:myfutureapp/gen/assets.gen.dart';

Assets.images.myImage.image()
```

---

## 📝 Common Usage Patterns

### Basic Image Widget
```dart
Assets.loginpage.logo.image(
  width: 100,
  height: 100,
  fit: BoxFit.cover,
)
```

### Get Path String
```dart
String path = Assets.loginpage.logo.path;
// Returns: 'assets/loginpage/logo.png'
```

### Use with Image.asset()
```dart
Image.asset(
  Assets.loginpage.logo.path,
  width: 100,
)
```

### Container Background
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

### CircleAvatar
```dart
CircleAvatar(
  backgroundImage: Assets.loginpage.logo.provider(),
  radius: 50,
)
```

### NetworkImage Fallback
```dart
FadeInImage(
  placeholder: Assets.images.placeholder.provider(),
  image: NetworkImage(url),
)
```

---

## 🎯 Folder Structure Mapping

| File Path | Generated Code |
|-----------|---------------|
| `assets/images/banner.png` | `Assets.images.banner` |
| `assets/icons/home.png` | `Assets.icons.home` |
| `assets/loginpage/logo.png` | `Assets.loginpage.logo` |

---

## ⚡ Commands Cheat Sheet

```bash
# Install dependencies
flutter pub get

# Generate once
dart run build_runner build --delete-conflicting-outputs

# Watch mode (auto-regenerate on changes)
dart run build_runner watch --delete-conflicting-outputs

# Clean generated files
dart run build_runner clean

# Clean and rebuild
dart run build_runner clean && dart run build_runner build --delete-conflicting-outputs
```

---

## 🔧 Configuration

### pubspec.yaml
```yaml
dev_dependencies:
  build_runner: ^2.10.5
  flutter_gen_runner: ^5.12.0

flutter_gen:
  output: lib/gen/
  line_length: 80
  integrations:
    flutter_svg: false
    rive: false
    lottie: false
```

---

## ✨ Benefits

✅ **Type Safety** - Compile-time errors for missing assets  
✅ **Auto-completion** - IDE suggests available assets  
✅ **No Typos** - No more runtime errors from path typos  
✅ **Auto-generated** - Updates automatically when you add/remove assets  
✅ **Organized** - Follows your folder structure  

---

## 🐛 Troubleshooting

**Assets not generating?**
```bash
flutter pub get
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs
```

**Import errors?**
```dart
import 'package:myfutureapp/gen/assets.gen.dart';
```

**Asset not found?**
- Check `pubspec.yaml` includes the asset folder
- Re-run build_runner after adding new assets

---

## 📚 More Info

See `FLUTTER_GEN_GUIDE.md` for detailed documentation.
