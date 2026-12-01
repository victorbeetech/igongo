// Small helpers for the Resort Experiences cards: which icon a kind of experience
// shows, and the colour of its badge. Colours come from the theme palette only.

import 'package:material_ui/material_ui.dart';

import '../../../theme/igongo_palette.dart';

/// The icon for an experience kind (the key the super admin picks); a house for unknown keys.
IconData experienceIcon(String key) => switch (key) {
  'dining' => Icons.menu_book_outlined,
  'museum' => Icons.account_balance_outlined,
  'hike' => Icons.trending_up,
  'pool' => Icons.pool_outlined,
  'spa' => Icons.spa_outlined,
  'events' => Icons.groups_outlined,
  'shop' => Icons.shopping_bag_outlined,
  _ => Icons.house_outlined,
};

/// The badge colour for an experience kind, from the theme: green for dining, amber for hikes, red for the rest.
Color experienceBadgeColour(IgongoPalette p, String key) => switch (key) {
  'dining' => p.success,
  'hike' => p.warning,
  _ => p.primaryDark,
};
