// The three quick actions under the hero card: Book stay, Dine in and Museum.
// They sit in one row, each card the same width and height, as the latest home design shows.
// Spa and Pool are reached from the area list lower on the home, so they are not repeated here.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import 'guest_quick_action.dart';

/// The row of three quick-action cards on the guest home.
class GuestQuickActions extends StatelessWidget {
  /// Creates the row; [onOpen] receives the screen ID to open.
  const GuestQuickActions({super.key, required this.onOpen});

  /// Called with the screen ID of the tapped action.
  final void Function(String screenId) onOpen;

  /// The screen for room booking (the Rooms list).
  static const _stay = 'S67-01';

  /// The food home, for dining.
  static const _dine = 'S62-01';

  /// The museum's home.
  static const _museum = 'S68-01';

  @override
  Widget build(BuildContext context) {
    // Step 1: the three actions in reading order, left to right.
    final actions = <GuestQuickAction>[
      GuestQuickAction(
        icon: Icons.hotel_outlined,
        title: 'Book stay',
        subtitle: 'Rooms and huts',
        onTap: () => onOpen(_stay),
      ),
      GuestQuickAction(
        icon: Icons.restaurant_outlined,
        title: 'Dine in',
        subtitle: 'Reserve table',
        onTap: () => onOpen(_dine),
      ),
      GuestQuickAction(
        icon: Icons.account_balance_outlined,
        title: 'Museum',
        subtitle: 'Cultural tour',
        onTap: () => onOpen(_museum),
      ),
    ];

    // Step 2: lay the cards side by side, each taking an equal share of the width,
    // with the same gap between them. Each card's height follows the row.
    return IntrinsicHeight(
      child: Row(
        children: [
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(width: IgongoSpace.xs),
            Expanded(child: actions[i]),
          ],
        ],
      ),
    );
  }
}
