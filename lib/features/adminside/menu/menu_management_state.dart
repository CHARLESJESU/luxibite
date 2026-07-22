import '../../userside/menu/models/food_item.dart';

class MenuManagementState {
  final bool isLoading;
  final bool isSaving;
  final bool isDeleting;
  final bool isGeneratingDescription;
  final List<FoodItem>? items;
  final String? errorMessage;
  final String? restaurantCode;

  const MenuManagementState({
    this.isLoading = false,
    this.isSaving = false,
    this.isDeleting = false,
    this.isGeneratingDescription = false,
    this.items,
    this.errorMessage,
    this.restaurantCode,
  });

  MenuManagementState copyWith({
    bool? isLoading,
    bool? isSaving,
    bool? isDeleting,
    bool? isGeneratingDescription,
    List<FoodItem>? items,
    String? errorMessage,
    String? restaurantCode,
  }) {
    return MenuManagementState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isDeleting: isDeleting ?? this.isDeleting,
      isGeneratingDescription:
          isGeneratingDescription ?? this.isGeneratingDescription,
      items: items ?? this.items,
      errorMessage: errorMessage,
      restaurantCode: restaurantCode ?? this.restaurantCode,
    );
  }
}
