import '../order_history/models/address.dart';

class UserProfile {
  final int userId;
  final String userCode;
  final String linkedRestaurantCode;
  final String username;
  final String useremail;
  final String phoneNumber;
  final Address? address;
  final bool isAddressProvided;
  final bool isRestaurantOwner;

  UserProfile({
    required this.userId,
    required this.userCode,
    required this.linkedRestaurantCode,
    required this.username,
    required this.useremail,
    required this.phoneNumber,
    this.address,
    required this.isAddressProvided,
    required this.isRestaurantOwner,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rd = json['responseData'] ?? json;
    return UserProfile(
      userId: (rd['userid'] as num?)?.toInt() ?? 0,
      userCode: rd['usercode'] ?? '',
      linkedRestaurantCode: rd['linkedrestaurantcode'] ?? '',
      username: rd['username'] ?? '',
      useremail: rd['useremail'] ?? '',
      phoneNumber: rd['phoneNumber'] ?? '',
      address: rd['address'] != null ? Address.fromJson(rd['address']) : null,
      isAddressProvided: rd['isaddressprvided'] ?? false,
      isRestaurantOwner: rd['isrestaurentowner'] ?? false,
    );
  }
}
