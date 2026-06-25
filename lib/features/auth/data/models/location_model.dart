class LocationModel {
  final int locationID;
  final String locationName;

  LocationModel({
    required this.locationID,
    required this.locationName,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      locationID: json['LocationID'] ?? 0,
      locationName: json['LocationName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "LocationID": locationID,
      "LocationName": locationName,
    };
  }
}