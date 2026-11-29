// The data for one tile in the "Resort Experiences" grid on the guest home.
// The tiles come from the guest role's layout, which the super admin edits, so the
// grid shows only what the hotel publishes.

import 'package:material_ui/material_ui.dart';

/// One experience tile: its name, its short line, its icon and the screen it opens.
class GuestExperience {
  /// Creates an experience tile.
  const GuestExperience({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.screenId,
    this.imageUrl = '',
  });

  /// The short name under the icon, such as "Museum".
  final String label;

  /// The line under the name, such as "Cultural tours".
  final String subtitle;

  /// The icon shown on the tile.
  final IconData icon;

  /// The screen the tile opens, by its ID (such as S68-01).
  final String screenId;

  /// The tile's picture address, or '' for the brand-red tile.
  final String imageUrl;
}
