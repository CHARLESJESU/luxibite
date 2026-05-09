import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/services/featureapiconnection/api_url.dart';
import 'package:myfutureapp/core/styles/logger.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

class AuthService {
  final Dio _dio = Dio();

  Future<Response> loginUser({
    required String useremail,
    required String userpassword,
  }) async {
    try {
      final payload = {"useremail": useremail, "userpassword": userpassword};
      final response = await _dio.post(ApiUrl.loginUrl, data: payload);

      appLogger.d('Login API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Login API Error', error: e);
      rethrow;
    }
  }

  Future<Response> signupUser({required Map<String, dynamic> data}) async {
    try {
      final response = await _dio.post(ApiUrl.signupurl, data: data);

      appLogger.d('Signup API Response: ${response.data}');
      return response;
    } on DioException catch (e) {
      appLogger.e('Signup API Error', error: e);
      rethrow;
    } catch (e) {
      appLogger.e('Signup API Error', error: e);
      rethrow;
    }
  }

  Future<Response> adminsignup({required Map<String, dynamic> data}) async {
    try {
      final response = await _dio.post(ApiUrl.adminSignupUrl, data: data);

      appLogger.d('Admin Signup API Response: ${response.data}');
      return response;
    } on DioException catch (e) {
      appLogger.e('Admin Signup API Error', error: e);
      rethrow;
    } catch (e) {
      appLogger.e('Admin Signup API Error', error: e);
      rethrow;
    }
  }

  Future<Response> forgotPassword({required String email}) async {
    try {
      final payload = {"email": email};
      final response = await _dio.post(ApiUrl.forgotPasswordUrl, data: payload);

      appLogger.d('Forgot Password API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Forgot Password API Error', error: e);
      rethrow;
    }
  }

  Future<Response> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final payload = {"email": email, "otp": otp};
      final response = await _dio.post(ApiUrl.verifyOtpUrl, data: payload);

      appLogger.d('Verify OTP API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Verify OTP API Error', error: e);
      rethrow;
    }
  }

  Future<Response> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      final payload = {"email": email, "newPassword": newPassword};
      final response = await _dio.post(ApiUrl.resetPasswordUrl, data: payload);

      appLogger.d('Reset Password API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Reset Password API Error', error: e);
      rethrow;
    }
  }
}
