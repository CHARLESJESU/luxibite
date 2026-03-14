import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/auth_service.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final authService = ref.read(authServiceProvider);
  return AuthRepository(authService);
});

class AuthRepository {
  final AuthService _authService;

  AuthRepository(this._authService);

  Future<dynamic> login(String email, String password) async {
    try {
      final response = await _authService.loginUser(
        useremail: email,
        userpassword: password,
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> signup(Map<String, dynamic> data) async {
    try {
      final response = await _authService.signupUser(data: data);
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> adminSignup(Map<String, dynamic> data) async {
    try {
      final response = await _authService.adminsignup(data: data);
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}
