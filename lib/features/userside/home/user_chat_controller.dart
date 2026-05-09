import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/logger.dart';
import '../../adminside/dashboard/chat_model.dart';

class UserChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final bool isVisible;
  final String? errorMessage;

  UserChatState({
    this.messages = const [],
    this.isLoading = false,
    this.isVisible = false,
    this.errorMessage,
  });

  UserChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    bool? isVisible,
    String? errorMessage,
  }) {
    return UserChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isVisible: isVisible ?? this.isVisible,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

final userChatControllerProvider = NotifierProvider<UserChatController, UserChatState>(() {
  return UserChatController();
});

class UserChatController extends Notifier<UserChatState> {
  @override
  UserChatState build() {
    return UserChatState();
  }

  void toggleVisibility() {
    state = state.copyWith(isVisible: !state.isVisible);
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final history = state.messages.map((m) => m.toJson()).toList();

    final userMessage = ChatMessage(
      role: 'user',
      content: text,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
      errorMessage: null,
    );

    try {
      final storageService = ref.read(storageServiceProvider);
      final userData = await storageService.get();
      final userCode = userData?['usercode'] ?? '';
      final restaurantCode = userData?['linkedrestaurantcode'] ?? '';

      final apiService = ref.read(apiServiceProvider);

      final response = await apiService.postUserChat(
        userCode: userCode.toString(),
        restaurantCode: restaurantCode.toString(),
        message: text,
        chatHistory: history,
      );

      if (response.data != null) {
        final chatResponse = ChatResponse.fromJson(response.data);
        final assistantMessage = ChatMessage(
          role: 'assistant',
          content: chatResponse.reply,
          timestamp: DateTime.now(),
        );

        state = state.copyWith(
          messages: [...state.messages, assistantMessage],
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to get response from AI',
        );
      }
    } catch (e) {
      appLogger.e('Error in user chat: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An error occurred. Please try again.',
      );
    }
  }

  void clearChat() {
    state = UserChatState();
  }
}
