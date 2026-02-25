class LocationModel {
  final int? id;
  final int userId;
  final String cityName;
  final double latitude;
  final double longitude;

  LocationModel({
    this.id,
    required this.userId,
    required this.cityName,
    required this.latitude,
    required this.longitude,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['id'],
      userId: json['user_id'],
      cityName: json['city_name'],
      latitude: double.parse(json['latitude'].toString()),
      longitude: double.parse(json['longitude'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'city_name': cityName,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
