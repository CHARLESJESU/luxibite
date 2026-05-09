class Address {
  final String buildingNameAndStreet;
  final String area;
  final String city;
  final String state;
  final String country;
  final String pincode;

  Address({
    required this.buildingNameAndStreet,
    required this.area,
    required this.city,
    required this.state,
    required this.country,
    required this.pincode,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        buildingNameAndStreet: json['buildingNameandstreet'] ?? '',
        area: json['area'] ?? '',
        city: json['city'] ?? '',
        state: json['state'] ?? '',
        country: json['country'] ?? '',
        pincode: json['pincode'] ?? '',
      );
}
