import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../core/constants/app_colors.dart';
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) => FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: SizedBox(
                width: 55.w,
                child: Image.asset(
                  'assets/logos/splashbgremoved.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.restaurant_menu,
                    color: AppColors.primary,
                    size: 20.w,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
