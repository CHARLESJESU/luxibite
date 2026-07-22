import 'package:go_router/go_router.dart';
import '../features/auth/auth_screen.dart';
import '../features/auth/admin_sign_up_screen.dart';
import '../features/auth/sign_up_screen.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/verify_otp_screen.dart';
import '../features/auth/reset_password_screen.dart';
import '../features/userside/home/home_screen.dart';
import '../widgets/bottom_navigation/user_bottom_nav.dart';
import '../widgets/bottom_navigation/admin_bottom_nav.dart';
import '../features/userside/settings/settings_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/adminside/restaurant/admin_restaurant_select_screen.dart';
import '../features/adminside/restaurant/register_restaurant_screen.dart';
import '../features/adminside/users/users_screen.dart';
import '../features/adminside/profile/admin_profile_screen.dart';
import '../features/adminside/dashboard/admin_chat_screen.dart';
import '../features/adminside/menu/menu_management_screen.dart';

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
        path: '/home',
        builder: (context, state) => const BottomNavShell(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminBottomNavShell(),
      ),
      GoRoute(
        path: '/admin/chat',
        builder: (context, state) => const AdminChatScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const AdminUsersScreen(),
      ),
      GoRoute(
        path: '/admin/profile',
        builder: (context, state) => const AdminProfileScreen(),
      ),
      GoRoute(
        path: '/admin/menu',
        builder: (context, state) => const MenuManagementScreen(),
      ),
      GoRoute(
        path: '/admin-restaurant-select',
        builder: (context, state) {
          final userCode = state.extra as String? ?? '';
          return AdminRestaurantSelectScreen(userCode: userCode);
        },
      ),
      GoRoute(
        path: '/register-restaurant',
        builder: (context, state) {
          final userCode = state.extra as String? ?? '';
          return RegisterRestaurantScreen(userCode: userCode);
        },
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
