import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../styles/logger.dart';

// Storage service provider
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

class StorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // Storage key
  static const String _userDataKey = 'user_data';

  // Save user data after successful login (excluding password)
  Future<void> save(Map<String, dynamic> responseData) async {
    try {
      // Create a copy and remove sensitive data
      final Map<String, dynamic> userData = Map.from(responseData);
      userData.remove('userpassword'); // Remove password

      // Convert to JSON string and store
      final String userDataJson = jsonEncode(userData);
      await _storage.write(key: _userDataKey, value: userDataJson);

      appLogger.i('User data saved successfully');
    } catch (e) {
      appLogger.e('Error saving user data: $e');
      throw Exception('Failed to save user data: $e');
    }
  }

  // Get stored user data
  Future<Map<String, dynamic>?> get() async {
    try {
      final String? userDataJson = await _storage.read(key: _userDataKey);
      if (userDataJson != null) {
        return jsonDecode(userDataJson) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      appLogger.e('Error reading user data: $e');
      return null;
    }
  }

  bool isRestaurantOwner(Map<String, dynamic>? userData) {
    if (userData == null || userData.isEmpty) return false;

    final dynamic value =
        userData['isrestaurentowner'] ??
        userData['isrestaurantowner'] ??
        userData['isRestaurantOwner'];

    if (value is bool) return value;
    if (value is num) return value == 1;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'yes';
    }
    return false;
  }

  Future<bool> isStoredUserRestaurantOwner() async {
    final userData = await get();
    return isRestaurantOwner(userData);
  }

  // Delete all stored user data
  Future<void> delete() async {
    try {
      await _storage.deleteAll();
      appLogger.i('User data deleted successfully');
    } catch (e) {
      appLogger.e('Error deleting user data: $e');
      throw Exception('Failed to delete user data: $e');
    }
  }
}
