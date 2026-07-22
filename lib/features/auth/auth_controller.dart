import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/styles/logger.dart';
import '../../core/services/storage_service.dart';
import 'auth_repository.dart';
import 'auth_state.dart';

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    return AuthInitial();
  }

  Future<void> login(String email, String password) async {
    state = AuthLoading();
    try {
      final repository = ref.read(authRepositoryProvider);
      final data = await repository.login(email, password);
      appLogger.d('LOGIN RESPONSE DATA: $data');

      if (data is Map) {
        final statusCode = data['statusCode'];
        final statusMessage = data['status']?.toString().toLowerCase();

        // Check for common success indicators
        bool isSuccess = false;
        if (statusCode == 200 || statusCode == '200') isSuccess = true;
        if (statusMessage == 'success' || statusMessage == 'true')
          isSuccess = true;

        // If explicitly failed or no success indicators found
        if (!isSuccess && (statusCode != null || statusMessage != null)) {
          String errorMessage =
              data['statusDescription'] ??
              data['errordescription'] ??
              data['message'] ??
              'Login failed';
          state = AuthFailure(errorMessage);
          return;
        }
      }
      // Store user data securely after successful login
      if (data is Map && data.containsKey('responseData')) {
        final storageService = ref.read(storageServiceProvider);
        await storageService.save(data['responseData']);
      }
      state = AuthSuccess(data);
    } catch (e) {
      String errorMessage = 'An error occurred';
      if (e is DioException) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('statusDescription')) {
          errorMessage = data['statusDescription'];
        } else if (data is Map && data.containsKey('errordescription')) {
          errorMessage = data['errordescription'];
        } else {
          errorMessage = e.message ?? e.toString();
        }
      } else {
        errorMessage = e.toString();
      }
      state = AuthFailure(errorMessage);
    }
  }

  Future<void> signup(Map<String, dynamic> data) async {
    state = AuthLoading();
    try {
      final repository = ref.read(authRepositoryProvider);
      final result = await repository.signup(data);

      // Check if the response data indicates success (statusCode == 200)
      if (result is Map && result.containsKey('statusCode')) {
        final statusCode = result['statusCode'];
        if (statusCode != 200 && statusCode != '200') {
          String errorMessage =
              result['statusDescription'] ??
              result['errordescription'] ??
              'Signup failed';
          state = AuthFailure(errorMessage);
          return;
        }
      }

      state = AuthSuccess(result);
    } catch (e) {
      String errorMessage = 'An error occurred';
      if (e is DioException) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('statusDescription')) {
          errorMessage = data['statusDescription'];
        } else if (data is Map && data.containsKey('errordescription')) {
          errorMessage = data['errordescription'];
        } else {
          errorMessage = e.message ?? e.toString();
        }
      } else {
        errorMessage = e.toString();
      }
      state = AuthFailure(errorMessage);
    }
  }

  Future<void> adminSignup(Map<String, dynamic> data) async {
    state = AuthLoading();
    try {
      final repository = ref.read(authRepositoryProvider);
      final result = await repository.adminSignup(data);

      if (result is Map && result.containsKey('statusCode')) {
        final statusCode = result['statusCode'];
        if (statusCode != 200 && statusCode != '200') {
          String errorMessage =
              result['statusDescription'] ??
              result['errordescription'] ??
              'Admin signup failed';
          state = AuthFailure(errorMessage);
          return;
        }
      }

      state = AuthSuccess(result);
    } catch (e) {
      String errorMessage = 'An error occurred';
      if (e is DioException) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('statusDescription')) {
          errorMessage = data['statusDescription'];
        } else if (data is Map && data.containsKey('errordescription')) {
          errorMessage = data['errordescription'];
        } else {
          errorMessage = e.message ?? e.toString();
        }
      } else {
        errorMessage = e.toString();
      }
      state = AuthFailure(errorMessage);
    }
  }

  void logout() async {
    state = AuthLoading();
    try {
      final storageService = ref.read(storageServiceProvider);
      await storageService.delete();
      state = AuthInitial();
    } catch (e) {
      appLogger.e('Error during logout: $e');
      // Still logout even if storage clear fails
      state = AuthInitial();
    }
  }
}
