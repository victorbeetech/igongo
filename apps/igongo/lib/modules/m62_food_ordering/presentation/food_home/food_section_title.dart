// The heading over one section of the Food tab's menu, such as "Grills & Barbecue",
// with the number of dishes on today on the right.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';

/// A section heading with its item count.
class FoodSectionTitle extends StatelessWidget {
  /// Creates the heading for [title], showing [count] dishes on today.
  const FoodSectionTitle({super.key, required this.title, required this.count});

  /// The section's name, from the menu.
  final String title;

  /// How many dishes in the section are on today.
  final int count;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    // Step 1: the name takes the free width on the left, and the count sits on the right on the same row.
    return Padding(
      padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.xl, IgongoSpace.lg, IgongoSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              title,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: p.text),
            ),
          ),
          const SizedBox(width: IgongoSpace.sm),
          Text('$count ${count == 1 ? 'item' : 'items'}', style: text.bodySmall?.copyWith(color: p.textMuted)),
        ],
      ),
    );
  }
}
