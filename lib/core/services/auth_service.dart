import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_url.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

class AuthService {
  final Dio _dio = Dio();

  Future<Response> loginUser({
    required String useremail,
    required String userpassword,
  }) async {
    try {
      final payload = {"useremail": useremail, "userpassword": userpassword};
      log('Login API Request: $payload');
      final response = await _dio.post(ApiUrl.loginUrl, data: payload);

      log('Login API Response: ${response.data}');
      return response;
    } catch (e) {
      log('Login API Error: $e');
      rethrow;
    }
  }

  Future<Response> signupUser({required Map<String, dynamic> data}) async {
    try {
      log('Signup API Request: ${data}');
      final response = await _dio.post(ApiUrl.signupurl, data: data);

      log('Signup API Response: ${response.data}');
      return response;
    } on DioException catch (e) {
      log('Signup API Error: ${e.response?.data}');
      rethrow;
    } catch (e) {
      log('Signup API Error: $e');
      rethrow;
    }
  }

  Future<Response> adminsignup({required Map<String, dynamic> data}) async {
    try {
      log('Admin Signup API Request: ${data}');
      final response = await _dio.post(ApiUrl.adminSignupUrl, data: data);

      log('Admin Signup API Response: ${response.data}');
      return response;
    } on DioException catch (e) {
      log('Admin Signup API Error: ${e.response?.data}');
      rethrow;
    } catch (e) {
      log('Admin Signup API Error: $e');
      rethrow;
    }
  }

  Future<Response> forgotPassword({required String email}) async {
    try {
      final payload = {"email": email};
      final response = await _dio.post(ApiUrl.forgotPasswordUrl, data: payload);

      log('Forgot Password API Response: ${response.data}');
      return response;
    } catch (e) {
      log('Forgot Password API Error: $e');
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

      log('Verify OTP API Response: ${response.data}');
      return response;
    } catch (e) {
      log('Verify OTP API Error: $e');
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

      log('Reset Password API Response: ${response.data}');
      return response;
    } catch (e) {
      log('Reset Password API Error: $e');
      rethrow;
    }
  }
}
