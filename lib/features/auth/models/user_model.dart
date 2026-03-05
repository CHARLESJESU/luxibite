class UserModel {
  final int userid;
  final String usercode;
  final String username;
  final String useremail;
  final String phoneNumber;
  final UserAddress address;
  final bool isaddressprvided;
  final bool isrestaurentowner;

  const UserModel({
    required this.userid,
    required this.usercode,
    required this.username,
    required this.useremail,
    required this.phoneNumber,
    required this.address,
    required this.isaddressprvided,
    required this.isrestaurentowner,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userid: json['userid'] ?? 0,
      usercode: json['usercode'] ?? '',
      username: json['username'] ?? '',
      useremail: json['useremail'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      address: UserAddress.fromJson(json['address'] ?? {}),
      isaddressprvided: json['isaddressprvided'] ?? false,
      isrestaurentowner: json['isrestaurentowner'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userid': userid,
      'usercode': usercode,
      'username': username,
      'useremail': useremail,
      'phoneNumber': phoneNumber,
      'address': address.toJson(),
      'isaddressprvided': isaddressprvided,
      'isrestaurentowner': isrestaurentowner,
    };
  }

  UserModel copyWith({
    int? userid,
    String? usercode,
    String? username,
    String? useremail,
    String? phoneNumber,
    UserAddress? address,
    bool? isaddressprvided,
    bool? isrestaurentowner,
  }) {
    return UserModel(
      userid: userid ?? this.userid,
      usercode: usercode ?? this.usercode,
      username: username ?? this.username,
      useremail: useremail ?? this.useremail,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      isaddressprvided: isaddressprvided ?? this.isaddressprvided,
      isrestaurentowner: isrestaurentowner ?? this.isrestaurentowner,
    );
  }

  @override
  String toString() {
    return 'UserModel(userid: $userid, usercode: $usercode, username: $username, useremail: $useremail, phoneNumber: $phoneNumber, address: $address, isaddressprvided: $isaddressprvided, isrestaurentowner: $isrestaurentowner)';
  }
}

class UserAddress {
  final String buildingNameandstreet;
  final String area;
  final String city;
  final String state;
  final String country;
  final String pincode;

  const UserAddress({
    required this.buildingNameandstreet,
    required this.area,
    required this.city,
    required this.state,
    required this.country,
    required this.pincode,
  });

  factory UserAddress.fromJson(Map<String, dynamic> json) {
    return UserAddress(
      buildingNameandstreet: json['buildingNameandstreet'] ?? '',
      area: json['area'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      country: json['country'] ?? '',
      pincode: json['pincode'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'buildingNameandstreet': buildingNameandstreet,
      'area': area,
      'city': city,
      'state': state,
      'country': country,
      'pincode': pincode,
    };
  }

  UserAddress copyWith({
    String? buildingNameandstreet,
    String? area,
    String? city,
    String? state,
    String? country,
    String? pincode,
  }) {
    return UserAddress(
      buildingNameandstreet:
          buildingNameandstreet ?? this.buildingNameandstreet,
      area: area ?? this.area,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      pincode: pincode ?? this.pincode,
    );
  }

  bool get isEmpty {
    return buildingNameandstreet.isEmpty &&
        area.isEmpty &&
        city.isEmpty &&
        state.isEmpty &&
        country.isEmpty &&
        pincode.isEmpty;
  }

  String get formattedAddress {
    final List<String> parts = [];
    if (buildingNameandstreet.isNotEmpty) parts.add(buildingNameandstreet);
    if (area.isNotEmpty) parts.add(area);
    if (city.isNotEmpty) parts.add(city);
    if (state.isNotEmpty) parts.add(state);
    if (country.isNotEmpty) parts.add(country);
    if (pincode.isNotEmpty) parts.add(pincode);

    return parts.join(', ');
  }

  @override
  String toString() {
    return 'UserAddress(buildingNameandstreet: $buildingNameandstreet, area: $area, city: $city, state: $state, country: $country, pincode: $pincode)';
  }
}
