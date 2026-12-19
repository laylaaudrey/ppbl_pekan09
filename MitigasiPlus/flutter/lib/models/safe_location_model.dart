class SafeLocationModel {
  final int id;
  final String name;
  final String? address;
  final String type; // 'indoor' or 'outdoor'
  final double lat;
  final double lng;
  final String? note;
  double? distance; // Distance in kilometers

  SafeLocationModel({
    required this.id,
    required this.name,
    this.address,
    required this.type,
    required this.lat,
    required this.lng,
    this.note,
    this.distance,
  });

  factory SafeLocationModel.fromJson(Map<String, dynamic> json) {
    return SafeLocationModel(
      id: json['id'] as int,
      name: json['name'] as String,
      address: json['address'] as String?,
      type: json['type'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      note: json['note'] as String?,
      distance: json['distance'] as double?,
    );
  }

  String get typeLabel {
    return type == 'indoor' ? 'Dalam Ruangan' : 'Luar Ruangan';
  }

  String get formattedDistance {
    if (distance == null) return '';
    if (distance! < 1) {
      return '${(distance! * 1000).toStringAsFixed(0)} m';
    }
    return '${distance!.toStringAsFixed(2)} km';
  }
}
