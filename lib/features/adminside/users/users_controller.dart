import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/logger.dart';
import 'users_model.dart';
import 'users_state.dart';

final usersControllerProvider = NotifierProvider<UsersController, UsersState>(
  UsersController.new,
);

class UsersController extends Notifier<UsersState> {
  @override
  UsersState build() {
    return const UsersState();
  }

  Future<void> fetchUsers() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final storageService = ref.read(storageServiceProvider);
      final userData = await storageService.get();
      
      final restaurantCode = userData?['linkedrestaurantcode'];
      
      if (restaurantCode == null || restaurantCode.toString().isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Restaurant code not found.',
        );
        return;
      }

      final apiService = ref.read(apiServiceProvider);
      final response = await apiService.getRestaurantLinkedUsers(
        restaurantCode: restaurantCode.toString(),
      );

      if (response.data != null && response.data['statusCode'] == '200') {
        final userListResponse = UserListResponse.fromJson(response.data);
        state = state.copyWith(
          isLoading: false,
          users: userListResponse.responseData,
        );
      } else {
        final errorMessage = response.data['statusDescription'] ?? 'Failed to fetch users';
        state = state.copyWith(
          isLoading: false,
          errorMessage: errorMessage,
        );
      }
    } catch (e) {
      appLogger.e('Error fetching users: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An error occurred while fetching users',
      );
    }
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}
