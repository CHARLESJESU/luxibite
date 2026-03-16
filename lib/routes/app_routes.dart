import 'package:go_router/go_router.dart';
import '../features/auth/auth_screen.dart';
import '../features/auth/admin_sign_up_screen.dart';
import '../features/auth/sign_up_screen.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/verify_otp_screen.dart';
import '../features/auth/reset_password_screen.dart';
import '../features/bottomnavrouter/adminbottomnav.dart';
import '../features/bottomnavrouter/bottomnav.dart';
import '../features/user/settings/settings_screen.dart';
import '../features/splash/splash_screen.dart';

class AppRoutes {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/admin-signup',
        builder: (context, state) => const AdminSignUpScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) {
          final email = state.extra as String;
          return VerifyOtpScreen(email: email);
        },
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) {
          final email = state.extra as String;
          return ResetPasswordScreen(email: email);
        },
      ),
      GoRoute(
        path: '/bottomnav',
        builder: (context, state) => const BottomNavScreen(),
      ),
      GoRoute(
        path: '/adminbottomnav',
        builder: (context, state) => const AdminBottomNavScreen(),
      ),
      GoRoute(path: '/home', redirect: (context, state) => '/bottomnav'),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
