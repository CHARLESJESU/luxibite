class ApiUrl {
  ApiUrl._();

  static const String baseUrl = 'https://myfuture-dotnet.fly.dev';
  static const String loginUrl = '$baseUrl/api/Myfuture/login';
  static const String signupurl = '$baseUrl/api/Myfuture/signup';
  static const String adminSignupUrl = '$baseUrl/api/Myfuture/adminsignup';
  static const String forgotPasswordUrl =
      '$baseUrl/api/Myfuture/forgotpassword';
  static const String verifyOtpUrl = '$baseUrl/api/Myfuture/verify-otp';
  static const String resetPasswordUrl = '$baseUrl/api/Myfuture/reset-password';
  static const String foodmenuUrl = '$baseUrl/api/Myfuture/R03/foodmenu';
  static const String orderAnalysisUrl =
      '$baseUrl/api/user/order-analysis';
}
