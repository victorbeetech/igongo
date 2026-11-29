// The unified Food header: ONE soft, lightly rounded container holding three
// stacked rows: the app row (outlet, place and history), the search row (search
// field and filter), and the Dine-in / Delivery / Takeaway switch. Each row is
// the existing widget; this file only puts them in one container.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';
import 'dining_mode_switch.dart';
import 'food_search_bar.dart';
import 'food_top_bar.dart';

/// The single header container with its three rows.
class FoodHeaderCard extends StatelessWidget {
  /// Creates the header. Every value comes from the screen; nothing is hard-coded here.
  const FoodHeaderCard({
    super.key,
    required this.venue,
    required this.location,
    required this.onHistory,
    required this.onSearch,
    required this.onFilter,
    required this.orderType,
    required this.onOrderType,
  });

  /// The venue name shown in the app row.
  final String venue;

  /// The hotel's address line from the admin; null hides it.
  final String? location;

  /// Called when the history button is tapped.
  final VoidCallback onHistory;

  /// Called with the search text on each change.
  final ValueChanged<String> onSearch;

  /// Called when the filter button is tapped.
  final VoidCallback onFilter;

  /// The chosen order type key (dine_in, delivery or takeaway).
  final String orderType;

  /// Called with the order type key that a segment chose.
  final ValueChanged<String> onOrderType;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Step 1: the soft, lightly rounded container (a small radius, not a pill) round the three rows.
    return Container(
      padding: const EdgeInsets.all(IgongoSpace.md),
      decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(IgongoRadius.md)),
      // Step 2: the three rows, stacked with a small gap between them.
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FoodTopBar(venue: venue, location: location, onHistory: onHistory),
          const SizedBox(height: IgongoSpace.sm),
          FoodSearchBar(onChanged: onSearch, onFilter: onFilter),
          const SizedBox(height: IgongoSpace.sm),
          DiningModeSwitch(selected: orderType, onSelected: onOrderType),
        ],
      ),
    );
  }
}
