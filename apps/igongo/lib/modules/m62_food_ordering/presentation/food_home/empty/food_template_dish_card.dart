// A template dish card for the Food tab when the menu is still empty. It has the
// same size and shape as a real DishCard, so the grid looks complete, but it shows
// only grey blocks: no name, no price and no sample dish. Once the super admin adds
// dishes through the API, the real DishCard replaces it.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/photo/photo_slot.dart';
import '../dish_card.dart';

/// A grey placeholder dish card, the same size as a real [DishCard].
class FoodTemplateDishCard extends StatelessWidget {
  /// Creates the template card.
  const FoodTemplateDishCard({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Step 1: the same frame as a real dish card, with the palette's border colour.
    return Semantics(
      label: 'Dish will appear here',
      child: SizedBox(
        height: kDishPhotoHeight + kDishBodyHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(IgongoRadius.lg),
            border: Border.all(color: p.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(IgongoRadius.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step 2: the picture area, empty until the dish has a photo.
                const PhotoSlot(
                  width: double.infinity,
                  height: kDishPhotoHeight,
                  asset: null,
                  icon: Icons.restaurant_outlined,
                ),
                // Step 3: grey bars stand where the name, description and price will go.
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(IgongoSpace.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: IgongoSpace.xs,
                      children: [
                        _TemplateBar(widthFactor: 0.7, color: p.surfaceAlt),
                        _TemplateBar(widthFactor: 0.45, color: p.surfaceAlt),
                        const Spacer(),
                        Row(
                          children: [
                            Expanded(child: _TemplateBar(widthFactor: 0.4, color: p.surfaceAlt)),
                            // Step 4: a disabled + button, so the card keeps the real layout.
                            Container(
                              width: IgongoTouch.minimum,
                              height: IgongoTouch.minimum,
                              decoration: BoxDecoration(color: p.surfaceAlt, shape: BoxShape.circle),
                              child: Icon(Icons.add, size: 18, color: p.textMuted),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One grey bar of a given fraction of the width, standing in for a line of text.
class _TemplateBar extends StatelessWidget {
  /// Creates a bar that is [widthFactor] of the available width.
  const _TemplateBar({required this.widthFactor, required this.color});

  /// The bar's width as a fraction of the space it has (0 to 1).
  final double widthFactor;

  /// The bar's grey fill colour, from the palette.
  final Color color;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: widthFactor,
    alignment: Alignment.centerLeft,
    child: Container(
      height: 10,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(IgongoRadius.sm)),
    ),
  );
}
