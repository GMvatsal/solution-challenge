class Location {
  final double lat;
  final double lng;

  Location({required this.lat, required this.lng});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lng': lng,
    };
  }
}

class NeedModel {
  final String id;
  final String category;
  final int urgency;
  final Location location;
  final String status;

  NeedModel({
    required this.id,
    required this.category,
    required this.urgency,
    required this.location,
    required this.status,
  });

  factory NeedModel.fromJson(Map<String, dynamic> json) {
    return NeedModel(
      id: json['id'] as String,
      category: json['category'] as String,
      urgency: json['urgency'] as int,
      location: Location.fromJson(json['location'] as Map<String, dynamic>),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'urgency': urgency,
      'location': location.toJson(),
      'status': status,
    };
  }
}
