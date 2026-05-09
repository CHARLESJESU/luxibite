class UserListResponse {
  final List<AdminUser>? responseData;
  final String? statusDescription;
  final String? statusCode;

  UserListResponse({
    this.responseData,
    this.statusDescription,
    this.statusCode,
  });

  factory UserListResponse.fromJson(Map<String, dynamic> json) {
    return UserListResponse(
      responseData: json['responseData'] != null
          ? (json['responseData'] as List).map((i) => AdminUser.fromJson(i)).toList()
          : null,
      statusDescription: json['statusDescription'],
      statusCode: json['statusCode'],
    );
  }
}

class AdminUser {
  final int? userid;
  final String? usercode;
  final String? linkedrestaurantcode;
  final String? username;
  final String? useremail;
  final String? phoneNumber;
  final AdminUserAddress? address;
  final bool? isaddressprvided;
  final bool? isrestaurentowner;

  AdminUser({
    this.userid,
    this.usercode,
    this.linkedrestaurantcode,
    this.username,
    this.useremail,
    this.phoneNumber,
    this.address,
    this.isaddressprvided,
    this.isrestaurentowner,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      userid: json['userid'],
      usercode: json['usercode'],
      linkedrestaurantcode: json['linkedrestaurantcode'],
      username: json['username'],
      useremail: json['useremail'],
      phoneNumber: json['phoneNumber'],
      address: json['address'] != null ? AdminUserAddress.fromJson(json['address']) : null,
      isaddressprvided: json['isaddressprvided'],
      isrestaurentowner: json['isrestaurentowner'],
    );
  }
}

class AdminUserAddress {
  final String? buildingNameandstreet;
  final String? area;
  final String? city;
  final String? state;
  final String? country;
  final String? pincode;

  AdminUserAddress({
    this.buildingNameandstreet,
    this.area,
    this.city,
    this.state,
    this.country,
    this.pincode,
  });

  factory AdminUserAddress.fromJson(Map<String, dynamic> json) {
    return AdminUserAddress(
      buildingNameandstreet: json['buildingNameandstreet'],
      area: json['area'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      pincode: json['pincode'],
    );
  }

  String get locationString => '${area ?? ''}, ${city ?? ''}';
}
