import 'users_model.dart';

class UsersState {
  final bool isLoading;
  final String? errorMessage;
  final List<AdminUser>? users;
  final String searchQuery;

  const UsersState({
    this.isLoading = false,
    this.errorMessage,
    this.users,
    this.searchQuery = '',
  });

  List<AdminUser>? get filteredUsers {
    if (users == null) return null;
    if (searchQuery.isEmpty) return users;
    return users!.where((user) {
      final name = user.username?.toLowerCase() ?? '';
      final email = user.useremail?.toLowerCase() ?? '';
      return name.contains(searchQuery.toLowerCase()) || 
             email.contains(searchQuery.toLowerCase());
    }).toList();
  }

  UsersState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<AdminUser>? users,
    String? searchQuery,
  }) {
    return UsersState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      users: users ?? this.users,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
