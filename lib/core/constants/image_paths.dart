/// MIGRATION GUIDE: From image_paths.dart to FlutterGen
/// 
/// This file is now DEPRECATED. Use the auto-generated assets from flutter_gen instead.
/// 
/// OLD WAY (Manual - Error Prone):
/// ```dart
/// class ImagePaths {
///   static const String logo = 'assets/loginpage/logo.png';
///   static const String banner = 'assets/images/banner.png';
/// }
/// 
/// // Usage:
/// Image.asset(ImagePaths.logo)
/// ```
/// 
/// NEW WAY (Auto-generated - Type Safe):
/// ```dart
/// import 'package:myfutureapp/gen/assets.gen.dart';
/// 
/// // Usage:
/// Assets.loginpage.logo.image()
/// // or
/// Image.asset(Assets.loginpage.logo.path)
/// ```
/// 
/// BENEFITS OF FLUTTER_GEN:
/// 1. ✅ Automatically generated when you add new images
/// 2. ✅ No need to manually update this file
/// 3. ✅ Type-safe - compile-time errors if asset doesn't exist
/// 4. ✅ Auto-completion in your IDE
/// 5. ✅ Organized by folder structure
/// 6. ✅ Helper methods for different use cases
/// 
/// HOW TO USE:
/// 
/// Step 1: Add your image to assets folder
///   Example: assets/images/my_image.png
/// 
/// Step 2: Update pubspec.yaml
///   flutter:
///     assets:
///       - assets/images/
/// 
/// Step 3: Run code generation
///   dart run build_runner build --delete-conflicting-outputs
/// 
/// Step 4: Use in your code
///   import 'package:myfutureapp/gen/assets.gen.dart';
///   
///   Assets.images.myImage.image(width: 100, height: 100)
/// 
/// CURRENT GENERATED ASSETS:
/// - Assets.loginpage.logo → 'assets/loginpage/logo.png'
/// 
/// To see all available assets, check: lib/gen/assets.gen.dart
/// 
/// For more details, see: FLUTTER_GEN_GUIDE.md

// This file is kept for reference only.
// DO NOT add new image paths here.
// Use flutter_gen instead.
