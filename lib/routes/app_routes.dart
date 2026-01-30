import 'package:go_router/go_router.dart';
import '../features/auth/auth_screen.dart';

class AppRoutes {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const AuthScreen()),
      // Add more routes here as needed
    ],
  );
}
