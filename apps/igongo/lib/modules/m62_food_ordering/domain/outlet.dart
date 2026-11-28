// A kitchen or bar that sells food (set by the super admin in Menus, S61).

import '../../../shared/api/api_client.dart';

/// One outlet, such as the main restaurant.
class Outlet {
  /// Creates an outlet. [open] is true when it takes orders right now.
  const Outlet({required this.key, required this.name, this.photoUrl, this.open = true, this.closedNote = ''});

  /// Reads one from the API's JSON. A missing `open` counts as open, so an older API still works.
  factory Outlet.fromJson(Json json) => Outlet(
    key: '${json['key']}',
    name: '${json['name']}',
    photoUrl: json['photoUrl'] as String?,
    open: json['open'] as bool? ?? true,
    closedNote: '${json['closedNote'] ?? ''}',
  );

  /// Its key, such as `restaurant`.
  final String key;

  /// Its name for people.
  final String name;

  /// The restaurant's photo, or null (the app shows a placeholder).
  final String? photoUrl;

  /// Whether it takes orders right now (its hours, and not temporarily closed).
  final bool open;

  /// Why it is closed, as the super admin wrote it. Empty when open or when no note was given.
  final String closedNote;

  /// What the venue card says: "Open for app orders", or "Closed" with the note.
  String get statusLine {
    // Step 1: an open restaurant says so.
    if (open) return 'Open for app orders';
    // Step 2: a closed one shows its note when there is one, else a plain line.
    return closedNote.isEmpty ? 'Closed right now' : 'Closed: $closedNote';
  }
}
