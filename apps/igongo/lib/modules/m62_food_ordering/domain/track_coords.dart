// A map point for the tracker: the rider's position or the delivery point.

/// A latitude and longitude pair, in degrees.
class TrackCoords {
  /// Creates the point.
  const TrackCoords({required this.lat, required this.lng});

  /// Reads a `{lat, lng}` object from the API's JSON, or null when either value is missing.
  static TrackCoords? fromJson(Object? json) {
    if (json is! Map) return null;
    final lat = (json['lat'] as num?)?.toDouble();
    final lng = (json['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;
    return TrackCoords(lat: lat, lng: lng);
  }

  /// Latitude in degrees.
  final double lat;

  /// Longitude in degrees.
  final double lng;
}
