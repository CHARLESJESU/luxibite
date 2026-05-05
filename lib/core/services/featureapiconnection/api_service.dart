import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/services/featureapiconnection/api_url.dart';
import 'package:myfutureapp/core/styles/logger.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

class ApiService {
	final Dio _dio = Dio();

	Future<Response> getOrderAnalysis({required String usercode}) async {

		try {
      final payload={
        'usercode': usercode,
      };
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

	Future<Response> postSmartSearch({required String restaurantCode, required String query}) async {
		try {
			final url = '${ApiUrl.baseUrl}/api/search/smart';
			final payload = {
				'restaurant_code': restaurantCode,
				'query': query,
			};
			appLogger.d('Smart Search API Payload: $payload');
			final response = await _dio.post(url, data: payload);
			appLogger.d('Smart Search API Response: ${response.data}');
			return response;
		} catch (e) {
			appLogger.e('Smart Search API Error', error: e);
			rethrow;
		}
	}
}

