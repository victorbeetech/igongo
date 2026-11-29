// One dish card in "From Our Hearth": the dish photo (or the placeholder), the name, the
// price, and two buttons, View and Order. Both open the dish page. Real menu items only.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/format/ugx.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/text/limited_text.dart';
import '../../../../m62_food_ordering/domain/menu_item.dart';
import '../../../../m62_food_ordering/presentation/dish/dish_hero.dart';

/// A dish card for the guest home. [onOpen] opens the dish page.
class GuestDishTile extends StatelessWidget {
  /// Creates the card for [item].
  const GuestDishTile({super.key, required this.item, required this.onOpen});

  /// The menu item shown.
  final MenuItem item;

  /// Called when View or Order is tapped.
  final VoidCallback onOpen;

  /// The photo's height on the card.
  static const double _photoHeight = 112;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Step 1: the card is a surface with a thin border and rounded corners.
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(IgongoRadius.lg),
        border: Border.all(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Step 2: the photo on top; the prep time badge is drawn on it by the shared widget.
          DishHero(photoUrls: item.galleryUrls, prepMinutes: item.prepMinutes, height: _photoHeight),
          Padding(
            padding: const EdgeInsets.all(IgongoSpace.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step 3: the name on one line, then the price and the View button on one row.
                LimitedText(
                  item.name,
                  maxLines: 2,
                  style: context.text.labelLarge?.copyWith(color: p.text, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: IgongoSpace.xxs),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ugx(item.price),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelLarge?.copyWith(color: p.primary, fontWeight: FontWeight.w700),
                      ),
                    ),
                    TextButton(
                      onPressed: onOpen,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(IgongoTouch.minimum, IgongoTouch.minimum),
                        padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.xs),
                      ),
                      child: Text('View', style: context.text.labelMedium?.copyWith(color: p.primary)),
                    ),
                  ],
                ),
                // Step 4: the Order button fills the card's width.
                const SizedBox(height: IgongoSpace.xxs),
                FilledButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.add, size: IgongoSpace.md),
                  label: Text('Order', style: context.text.labelMedium?.copyWith(color: p.onPrimary)),
                  style: FilledButton.styleFrom(
                    backgroundColor: p.primary,
                    foregroundColor: p.onPrimary,
                    minimumSize: const Size.fromHeight(IgongoTouch.minimum),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
