import 'package:flutter_riverpod/flutter_riverpod.dart';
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
      state = AuthSuccess(data);
    } catch (e) {
      state = AuthFailure(e.toString());
    }
  }
}
