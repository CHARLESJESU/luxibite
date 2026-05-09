import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/logger.dart';
import 'profile_state.dart';
import 'profile_model.dart';

final profileControllerProvider = NotifierProvider<ProfileController, ProfileState>(ProfileController.new);

class ProfileController extends Notifier<ProfileState> {
  @override
  ProfileState build() => const ProfileState();

  Future<void> loadProfile() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final storage = ref.read(storageServiceProvider);
      final userData = await storage.get();
      final userCode = (userData?['usercode'] ?? userData?['userCode'])?.toString();

      if (userCode == null || userCode.isEmpty) {
        state = state.copyWith(isLoading: false, errorMessage: 'No user code in storage');
        return;
      }

      final api = ref.read(apiServiceProvider);
      final response = await api.getUserDetails(userCode: userCode);

      UserProfile profile = UserProfile.fromJson(response.data ?? {});

      state = state.copyWith(isLoading: false, profile: profile);
    } catch (e) {
      appLogger.e('Profile load failed', error: e);
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}
