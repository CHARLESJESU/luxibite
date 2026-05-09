import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/services/storage_service.dart';
import '../../core/styles/logger.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _checkStorageAndNavigate();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _animationController.forward();
  }

  void _checkStorageAndNavigate() async {
    try {
      // Show splash for at least 1 second
      await Future.delayed(const Duration(seconds: 1));

      // Check if user data exists in storage
      final storageService = ref.read(storageServiceProvider);
      final userData = await storageService.get();

      if (!mounted) return;

      if (userData != null && userData.isNotEmpty) {
        final isOwner = userData['isrestaurentowner'] == true || 
                        userData['isRestaurentOwner'] == true;
        final linkedRestaurantCode = userData['linkedrestaurantcode'];
        final userCode = userData['usercode']?.toString() ?? '';
        
        if (isOwner) {
          if (linkedRestaurantCode != null && linkedRestaurantCode.toString().isNotEmpty) {
            appLogger.i('User is restaurant owner with linked restaurant, navigating to admin dashboard');
            context.go('/admin');
          } else {
            appLogger.i('User is restaurant owner but no restaurant linked, navigating to restaurant selection');
            context.go('/admin-restaurant-select', extra: userCode);
          }
        } else {
          appLogger.i('User data found, navigating to home');
          context.go('/home');
        }
      } else {
        // No user data, navigate to auth
        appLogger.i('No user data found, navigating to auth');
        context.go('/auth');
      }
    } catch (e) {
      // Error occurred, navigate to auth as fallback
      appLogger.e('Error checking storage: $e');
      if (mounted) {
        context.go('/auth');
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.primaryDark],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo with animation
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) => FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Image.asset(
                        'assets/loginpage/logo.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback if image fails to load
                          return Icon(
                            Icons.restaurant_menu,
                            color: AppColors.primary,
                            size: 15.w,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 4.h),
            // App name with animation
            AnimatedBuilder(
              animation: _fadeAnimation,
              builder: (context, child) => FadeTransition(
                opacity: _fadeAnimation,
                child: Text(
                  l10n?.appTitle ?? 'Savor the Moment',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                  ),
                ),
              ),
            ),
            SizedBox(height: 1.h),
            // Subtitle with animation
            AnimatedBuilder(
              animation: _fadeAnimation,
              builder: (context, child) => FadeTransition(
                opacity: _fadeAnimation,
                child: Text(
                  l10n?.splashLoading ?? 'Loading...',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white70,
                    fontSize: 12.sp,
                  ),
                ),
              ),
            ),
            SizedBox(height: 6.h),
            // Loading indicator
            AnimatedBuilder(
              animation: _fadeAnimation,
              builder: (context, child) => FadeTransition(
                opacity: _fadeAnimation,
                child: const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
