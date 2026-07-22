import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/services/featureapiconnection/api_url.dart';
import 'package:myfutureapp/core/styles/logger.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

class ApiService {
  final Dio _dio = Dio();

  Future<Response> getOrderAnalysis({required String usercode}) async {
    try {
      final payload = {'usercode': usercode};
      appLogger.d('Order Analysis API Payload: $payload');
      final response = await _dio.get(
        ApiUrl.orderAnalysisUrl,
        queryParameters: payload,
      );

      appLogger.d('Order Analysis API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Order Analysis API Error', error: e);
      rethrow;
    }
  }

  Future<Response> getFoodMenu({required String restaurantCode}) async {
    try {
      final url = '${ApiUrl.baseUrl}/api/Myfuture/$restaurantCode/foodmenu';
      appLogger.d('Food Menu API URL: $url');
      final response = await _dio.get(url);
      appLogger.d('Food Menu API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Food Menu API Error', error: e);
      rethrow;
    }
  }

  Future<Response> postSmartSearch({
    required String restaurantCode,
    required String query,
  }) async {
    try {
      final url = '${ApiUrl.baseUrl}/api/search/smart';
      final payload = {'restaurant_code': restaurantCode, 'query': query};
      appLogger.d('Smart Search API Payload: $payload');
      final response = await _dio.post(url, data: payload);
      appLogger.d('Smart Search API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Smart Search API Error', error: e);
      rethrow;
    }
  }

  Future<Response> getOrders({required String userCode}) async {
    try {
      final url = '${ApiUrl.baseUrl}/api/Myfuture/user/$userCode/orders';
      appLogger.d('Orders API URL: $url');
      final response = await _dio.get(url);
      appLogger.d('Orders API Response status: ${response.statusCode}');
      return response;
    } catch (e) {
      appLogger.e('Orders API Error', error: e);
      rethrow;
    }
  }

  Future<Response> getFoodDetails({
    required String restaurantCode,
    required String foodCode,
  }) async {
    try {
      final url =
          '${ApiUrl.baseUrl}/api/Myfuture/$restaurantCode/fooddetails/$foodCode';
      appLogger.d('Food Details API URL: $url');
      final response = await _dio.get(url);
      appLogger.d('Food Details API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Food Details API Error', error: e);
      rethrow;
    }
  }

  Future<Response> getUserDetails({required String userCode}) async {
    try {
      final url = '${ApiUrl.baseUrl}/api/Myfuture/user/$userCode/details';
      appLogger.d('User Details API URL: $url');
      final response = await _dio.get(url);
      appLogger.d('User Details API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('User Details API Error', error: e);
      rethrow;
    }
  }

  Future<Response> getRestaurantDetails({
    required String restaurantCode,
  }) async {
    try {
      final url =
          '${ApiUrl.baseUrl}/api/Myfuture/restaurant/$restaurantCode/restaurantdetails';
      appLogger.d('Restaurant Details API URL: $url');
      final response = await _dio.get(url);
      appLogger.d('Restaurant Details API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Restaurant Details API Error', error: e);
      rethrow;
    }
  }

  Future<Response> updateLinkedRestaurantCode({
    required String userCode,
    String? restaurantCode,
  }) async {
    try {
      final url =
          '${ApiUrl.baseUrl}/api/Myfuture/user/$userCode/linkedrestaurantcode';
      final payload = {'restaurantCode': restaurantCode};
      appLogger.d('Update Linked Restaurant API URL: $url');
      appLogger.d('Update Linked Restaurant Payload: $payload');
      final response = await _dio.put(url, data: payload);
      appLogger.d('Update Linked Restaurant Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Update Linked Restaurant API Error', error: e);
      rethrow;
    }
  }

  Future<Response> getAdminRestaurantDetails() async {
    try {
      final url = '${ApiUrl.baseUrl}/api/Myfuture/adminrestaurantdetails';
      appLogger.d('Admin Restaurant Details API URL: $url');
      final response = await _dio.get(url);
      appLogger.d('Admin Restaurant Details API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Admin Restaurant Details API Error', error: e);
      rethrow;
    }
  }

  Future<Response> placeOrder({
    required String userCode,
    required String restaurantCode,
    required List<Map<String, dynamic>> items,
    required double totalAmount,
    required Map<String, dynamic> deliveryAddress,
    required String orderStatus,
    required String deliveredDate,
    required String deliveredTime,
  }) async {
    try {
      final url = '${ApiUrl.baseUrl}/api/Myfuture/placeorder';
      final payload = {
        'userCode': userCode,
        'restaurantCode': restaurantCode,
        'items': items,
        'totalAmount': totalAmount,
        'deliveryAddress': deliveryAddress,
        'orderStatus': orderStatus,
        'deliveredDate': deliveredDate,
        'deliveredTime': deliveredTime,
      };
      appLogger.d('Place Order API URL: $url');
      appLogger.d('Place Order API Payload: $payload');
      final response = await _dio.post(url, data: payload);
      appLogger.d('Place Order API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Place Order API Error', error: e);
      rethrow;
    }
  }

  Future<Response> getRestaurantOrderAnalytics({
    required String restaurantCode,
  }) async {
    try {
      final url = ApiUrl.restaurantOrderAnalyticsUrl(restaurantCode);
      appLogger.d('Restaurant Order Analytics API URL: $url');
      final response = await _dio.get(url);
      appLogger.d('Restaurant Order Analytics API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Restaurant Order Analytics API Error', error: e);
      rethrow;
    }
  }

  Future<Response> getRestaurantOrders({required String restaurantCode}) async {
    try {
      final url = ApiUrl.restaurantOrdersUrl(restaurantCode);
      appLogger.d('Restaurant Orders API URL: $url');
      final response = await _dio.get(url);
      appLogger.d(
        'Restaurant Orders API Response status: ${response.statusCode}',
      );
      return response;
    } catch (e) {
      appLogger.e('Restaurant Orders API Error', error: e);
      rethrow;
    }
  }

  Future<Response> getRestaurantLinkedUsers({
    required String restaurantCode,
  }) async {
    try {
      final url = ApiUrl.restaurantLinkedUsersUrl(restaurantCode);
      appLogger.d('Restaurant Linked Users API URL: $url');
      final response = await _dio.get(url);
      appLogger.d(
        'Restaurant Linked Users API Response status: ${response.statusCode}',
      );
      return response;
    } catch (e) {
      appLogger.e('Restaurant Linked Users API Error', error: e);
      rethrow;
    }
  }

  Future<Response> postChat({
    required String restaurantCode,
    required String message,
    required List<Map<String, String>> chatHistory,
  }) async {
    try {
      final url = ApiUrl.chatUrl;
      appLogger.d('Chat API URL: $url');
      final response = await _dio.post(
        url,
        data: {
          'restaurantCode': restaurantCode,
          'message': message,
          'chatHistory': chatHistory,
        },
      );
      appLogger.d('Chat API Response: ${response.data}');
      return response;
    } catch (e) {
      if (e is DioException) {
        appLogger.e('Chat API Error Response Body: ${e.response?.data}');
      }
      appLogger.e('Chat API Error', error: e);
      rethrow;
    }
  }

  Future<Response> getSalesInsights({required String restaurantCode}) async {
    try {
      final url = '${ApiUrl.baseUrl}/api/admin/sales-insight';
      final payload = {'restaurantCode': restaurantCode};
      appLogger.d('Sales Insights API Payload: $payload');
      final response = await _dio.post(url, data: payload);
      appLogger.d('Sales Insights API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Sales Insights API Error', error: e);
      rethrow;
    }
  }

  Future<Response> changePassword({
    required String userCode,
    required String newPassword,
  }) async {
    try {
      final url = '${ApiUrl.baseUrl}/api/Myfuture/user/$userCode/password';
      final payload = {'newPassword': newPassword};
      appLogger.d('Change Password API URL: $url');
      final response = await _dio.put(url, data: payload);
      appLogger.d('Change Password API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Change Password API Error', error: e);
      rethrow;
    }
  }

  Future<Response> addFoodItem({
    required String foodname,
    required double cost,
    required String foodimage,
    required String modeoffood,
    required String foodcategory,
    required String fooddescription,
    required bool isAvailable,
    required String restaurantCode,
  }) async {
    try {
      final payload = {
        'foodname': foodname,
        'cost': cost,
        'foodimage': foodimage,
        'modeoffood': modeoffood,
        'foodcategory': foodcategory,
        'fooddescription': fooddescription,
        'isAvailable': isAvailable,
        'restaurantCode': restaurantCode,
      };
      appLogger.d('Add Food Item API Payload: $payload');
      final response = await _dio.post(ApiUrl.addFoodItemUrl, data: payload);
      appLogger.d('Add Food Item API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Add Food Item API Error', error: e);
      rethrow;
    }
  }

  Future<Response> editFoodItem({
    required String restaurantCode,
    required String foodCode,
    required String foodname,
    required double cost,
    required String foodimage,
    required String modeoffood,
    required String foodcategory,
    required String fooddescription,
    required bool isAvailable,
  }) async {
    try {
      final url = ApiUrl.editFoodItemUrl(restaurantCode, foodCode);
      final payload = {
        'foodname': foodname,
        'cost': cost,
        'foodimage': foodimage,
        'modeoffood': modeoffood,
        'foodcategory': foodcategory,
        'fooddescription': fooddescription,
        'isAvailable': isAvailable,
        'restaurantCode': restaurantCode,
      };
      appLogger.d('Edit Food Item API URL: $url');
      appLogger.d('Edit Food Item API Payload: $payload');
      final response = await _dio.put(url, data: payload);
      appLogger.d('Edit Food Item API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Edit Food Item API Error', error: e);
      rethrow;
    }
  }

  Future<Response> deleteFoodItem({
    required String restaurantCode,
    required String foodCode,
  }) async {
    try {
      final url = ApiUrl.deleteFoodItemUrl(restaurantCode, foodCode);
      appLogger.d('Delete Food Item API URL: $url');
      final response = await _dio.delete(url);
      appLogger.d('Delete Food Item API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Delete Food Item API Error', error: e);
      rethrow;
    }
  }

  Future<Response> updateAddress({
    required String userCode,
    required String buildingNameandstreet,
    required String area,
    required String city,
    required String state,
    required String country,
    required String pincode,
  }) async {
    try {
      final url = ApiUrl.updateAddressUrl(userCode);
      final payload = {
        'buildingNameandstreet': buildingNameandstreet,
        'area': area,
        'city': city,
        'state': state,
        'country': country,
        'pincode': pincode,
      };
      appLogger.d('Update Address API URL: $url');
      appLogger.d('Update Address API Payload: $payload');
      final response = await _dio.put(url, data: payload);
      appLogger.d('Update Address API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Update Address API Error', error: e);
      rethrow;
    }
  }

  Future<Response> generateDescription({
    required String foodname,
    required String foodcategory,
    required String modeoffood,
  }) async {
    try {
      final payload = {
        'foodname': foodname,
        'foodcategory': foodcategory,
        'modeoffood': modeoffood,
      };
      appLogger.d('Generate Description API Payload: $payload');
      final response = await _dio.post(
        ApiUrl.generateDescriptionUrl,
        data: payload,
      );
      appLogger.d('Generate Description API Response: ${response.data}');
      return response;
    } catch (e) {
      appLogger.e('Generate Description API Error', error: e);
      rethrow;
    }
  }

  Future<Response> postUserChat({
    required String userCode,
    required String restaurantCode,
    required String message,
    required List<Map<String, String>> chatHistory,
  }) async {
    try {
      final url = ApiUrl.chatUrl;
      final payload = {
        'usercode': userCode,
        'restaurantCode': restaurantCode,
        'message': message,
        'chatHistory': chatHistory,
      };
      appLogger.d('User Chat API Payload: $payload');
      final response = await _dio.post(url, data: payload);
      appLogger.d('User Chat API Response: ${response.data}');
      return response;
    } catch (e) {
      if (e is DioException) {
        appLogger.e('User Chat API Error Response Body: ${e.response?.data}');
      }
      appLogger.e('User Chat API Error', error: e);
      rethrow;
    }
  }
}
