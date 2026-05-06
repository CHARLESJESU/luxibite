import 'profile_model.dart';

class ProfileState {
  final bool isLoading;
  final String? errorMessage;
  final UserProfile? profile;

  const ProfileState({
    this.isLoading = false,
    this.errorMessage,
    this.profile,
  });

  ProfileState copyWith({bool? isLoading, String? errorMessage, UserProfile? profile}) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      profile: profile ?? this.profile,
    );
  }
}
