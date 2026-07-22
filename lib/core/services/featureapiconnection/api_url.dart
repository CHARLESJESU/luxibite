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
  static const String orderAnalysisUrl = '$baseUrl/api/user/order-analysis';
  static String restaurantOrderAnalyticsUrl(String restaurantCode) =>
      '$baseUrl/api/Myfuture/restaurant/$restaurantCode/orderanalytics';
  static String restaurantOrdersUrl(String restaurantCode) =>
      '$baseUrl/api/Myfuture/$restaurantCode/orders';
  static String restaurantLinkedUsersUrl(String restaurantCode) =>
      '$baseUrl/api/Myfuture/restaurant/$restaurantCode/linkedusers';
  static const String chatUrl = '$baseUrl/api/admin/chat';
  static const String addFoodItemUrl = '$baseUrl/api/Myfuture/addreceipy';
  static const String generateDescriptionUrl =
      '$baseUrl/api/admin/generate-description';
  static String editFoodItemUrl(String restaurantCode, String foodCode) =>
      '$baseUrl/api/Myfuture/$restaurantCode/editreceipy/$foodCode';
  static String deleteFoodItemUrl(String restaurantCode, String foodCode) =>
      '$baseUrl/api/Myfuture/$restaurantCode/deletereceipy/$foodCode';
  static String updateAddressUrl(String userCode) =>
      '$baseUrl/api/Myfuture/$userCode/updateaddress';
}
