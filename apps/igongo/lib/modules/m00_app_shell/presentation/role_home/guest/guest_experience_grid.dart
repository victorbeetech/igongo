// The "Resort Experiences" grid: three square tiles to a row, up to nine tiles. When the
// hotel has published no tiles for the guest role, it shows a short honest line instead.

import 'dart:math' as math;

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import 'guest_experience.dart';
import 'guest_experience_card.dart';

/// The grid of experience tiles. [onOpen] receives the screen ID of the tapped tile.
class GuestExperienceGrid extends StatelessWidget {
  /// Creates the grid for [items].
  const GuestExperienceGrid({super.key, required this.items, required this.onOpen});

  /// The tiles, in the order the layout gives them (only the first nine show).
  final List<GuestExperience> items;

  /// Called with the screen ID when a tile is tapped.
  final ValueChanged<String> onOpen;

  /// How many tiles fit the design's grid.
  static const int maxItems = 9;

  /// How many tiles sit on one row.
  static const int perRow = 3;

  @override
  Widget build(BuildContext context) {
    // Step 1: no tiles from the layout yet, so say so in words.
    if (items.isEmpty) {
      return Text(
        'Resort experiences will appear here.',
        style: context.text.bodyMedium?.copyWith(color: context.palette.textMuted),
      );
    }
    // Step 2: keep the first nine tiles and cut them into rows of three.
    final shown = items.take(maxItems).toList();
    final rows = <List<GuestExperience>>[
      for (var i = 0; i < shown.length; i += perRow) shown.sublist(i, math.min(i + perRow, shown.length)),
    ];
    // Step 3: each row is three equal square cells; a short last row keeps empty cells so the width holds.
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: IgongoSpace.sm),
            child: Row(
              children: [
                for (final item in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.xxs),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: GuestExperienceCard(item: item, onTap: () => onOpen(item.screenId)),
                      ),
                    ),
                  ),
                for (var k = row.length; k < perRow; k++) const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
      ],
    );
  }
}
