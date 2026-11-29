// The card under the photo: the menu section, the dish name, the price, the
// description, dietary tags and allergens. Every value comes from the menu API;
// a value the menu does not have yet is left out rather than shown as a placeholder.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/format/key_words.dart';
import '../../../../shared/format/ugx.dart';
import '../../../../shared/theme/theme.dart';
import '../../domain/menu_item.dart';
import 'dish_badge.dart';
import 'dish_description.dart';

/// The dish's name, price, description and tags.
class DishOverviewCard extends StatelessWidget {
  /// Creates the card for [item].
  const DishOverviewCard({super.key, required this.item});

  /// The dish shown.
  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return Container(
      padding: const EdgeInsets.all(IgongoSpace.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(IgongoRadius.lg),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step 1: the menu section in the red accent (the kitchen and serves are not in the menu yet, so they are not shown).
          Text(
            item.section.toUpperCase(),
            style: text.labelSmall?.copyWith(color: palette.primaryText, letterSpacing: 1.2),
          ),
          const SizedBox(height: IgongoSpace.xs),
          // Step 3: the name, in the brand face.
          Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.headlineSmall),
          const SizedBox(height: IgongoSpace.sm),
          // Step 4: the price, from the menu.
          Text(
            ugx(item.price),
            style: text.titleLarge?.copyWith(color: palette.primaryText, fontWeight: FontWeight.w700),
          ),
          // Step 5: the description, when the restaurant wrote one.
          if (item.description case final d? when d.isNotEmpty) ...[
            const SizedBox(height: IgongoSpace.md),
            DishDescription(text: d),
          ],
          // Step 6: dietary tags and allergens, with a divider above them.
          if (item.tags.isNotEmpty || item.allergens.isNotEmpty) ...[
            const SizedBox(height: IgongoSpace.md),
            Divider(height: 1, color: palette.border),
            const SizedBox(height: IgongoSpace.md),
            Wrap(
              spacing: IgongoSpace.sm,
              runSpacing: IgongoSpace.sm,
              children: [
                for (final tag in item.tags)
                  DishBadge(
                    label: keyWords(tag),
                    background: palette.surfaceAlt,
                    foreground: palette.text,
                    border: palette.border,
                  ),
                if (item.allergens.isNotEmpty)
                  DishBadge(
                    label: 'Contains: ${item.allergens.map(keyWords).join(', ')}',
                    icon: Icons.warning_amber_rounded,
                    background: palette.error.withValues(alpha: 0.1),
                    foreground: palette.error,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
