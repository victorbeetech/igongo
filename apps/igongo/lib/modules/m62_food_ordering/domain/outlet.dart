// A kitchen or bar that sells food (set by the super admin in Menus, S61).
// It carries its photos, its opening hours, whether it is shut for now, and
// whether it takes orders at this moment (`open`). All of it comes from the API.

import '../../../shared/api/api_client.dart';
import 'day_hours.dart';

/// One outlet, such as the main restaurant.
class Outlet {
  /// Creates an outlet.
  const Outlet({
    required this.key,
    required this.name,
    this.photoUrl,
    this.photos = const [],
    this.hours,
    this.temporarilyClosed = false,
    this.closedNote,
    this.open = true,
    this.description,
  });

  /// Reads one from the API's JSON.
  factory Outlet.fromJson(Json json) {
    // Step 1: the seven days of hours, Sunday first; null when no hours are set (always open).
    final rawHours = json['hours'];
    final hours = rawHours is List ? [for (final d in rawHours) DayHours.fromJsonOrNull(d)] : null;
    // Step 2: the gallery's addresses, in order.
    final rawPhotos = json['photos'];
    final photos = rawPhotos is List ? [for (final p in rawPhotos) if (p is Map && p['url'] != null) '${p['url']}'] : const <String>[];
    // Step 3: the rest of the fields.
    return Outlet(
      key: '${json['key']}',
      name: '${json['name']}',
      photoUrl: json['photoUrl'] as String?,
      photos: photos,
      hours: hours,
      temporarilyClosed: json['temporarilyClosed'] == true,
      closedNote: json['closedNote'] as String?,
      open: json['open'] != false,
      description: json['description'] as String?,
    );
  }

  /// Its key, such as `restaurant`.
  final String key;

  /// Its name for people.
  final String name;

  /// The restaurant's thumbnail, or null (the app shows a placeholder).
  final String? photoUrl;

  /// Every photo of the restaurant, in gallery order (empty until one is added).
  final List<String> photos;

  /// Seven days, Sunday first; a null day is closed. Null means always open.
  final List<DayHours?>? hours;

  /// Shut by the hotel for now, whatever the hours say.
  final bool temporarilyClosed;

  /// The note to show while it is shut, or null.
  final String? closedNote;

  /// True when the restaurant takes orders at this moment.
  final bool open;

  /// A short line about the venue for guests, or null when the hotel has not written one.
  final String? description;
}
