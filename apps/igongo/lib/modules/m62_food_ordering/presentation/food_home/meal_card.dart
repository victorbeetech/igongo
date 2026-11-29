// One meal in a section of the Food tab: a square thumbnail with the prep time on
// its corner (only when the kitchen has set one), the name, its description, the
// price in UGX and a View dish button. Every value comes from the menu API.
// Tapping the card or the button opens the dish page.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';
import '../../../../shared/ui/photo/photo_slot.dart';

/// The thumbnail's side length; it is a square on the left of the card.
const double kMealThumbSize = 104;

/// A meal card for one dish in the Food tab's menu.
class MealCard extends StatelessWidget {
  /// Creates the card for one dish.
  const MealCard({
    super.key,
    required this.name,
    required this.price,
    required this.onView,
    this.description,
    this.photo,
    this.prepMinutes = 0,
  });

  /// The dish's name.
  final String name;

  /// The price as text, such as "UGX 28,000".
  final String price;

  /// Called when the card or its View dish button is tapped.
  final VoidCallback onView;

  /// A short line about the dish, if the menu has one.
  final String? description;

  /// The picture's address, or null for the placeholder until the dish has one.
  final String? photo;

  /// Minutes to prepare, from the menu; 0 hides the prep-time tag.
  final int prepMinutes;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final line = description ?? '';
    // Step 1: the card frame with a soft edge; the whole card is one tap target.
    return Semantics(
      button: true,
      label: '$name, $price',
      child: Material(
        color: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(IgongoRadius.lg),
          side: BorderSide(color: p.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onView,
          child: Padding(
            padding: const EdgeInsets.all(IgongoSpace.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step 2: the thumbnail, with the prep-time tag on its corner when the kitchen has set one.
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(IgongoRadius.md),
                      child: PhotoSlot(
                        width: kMealThumbSize,
                        height: kMealThumbSize,
                        asset: photo,
                        icon: Icons.restaurant_outlined,
                      ),
                    ),
                    if (prepMinutes > 0)
                      Positioned(
                        left: IgongoSpace.xs,
                        bottom: IgongoSpace.xs,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(IgongoRadius.sm),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.xs, vertical: IgongoSpace.xxs),
                            child: Text('$prepMinutes min', style: text.labelSmall?.copyWith(color: p.text)),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: IgongoSpace.md),
                // Step 3: the name, the description, then the price with the View dish button.
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: p.text),
                      ),
                      // The description is left out entirely when the menu has none, so no empty line shows.
                      if (line.isNotEmpty) ...[
                        const SizedBox(height: IgongoSpace.xxs),
                        Text(
                          line,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(color: p.textMuted),
                        ),
                      ],
                      const SizedBox(height: IgongoSpace.sm),
                      // Wrap moves the button under the price when the text is large, so nothing is cut off.
                      Wrap(
                        spacing: IgongoSpace.sm,
                        runSpacing: IgongoSpace.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            price,
                            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: p.primaryText),
                          ),
                          FilledButton(
                            onPressed: onView,
                            style: FilledButton.styleFrom(
                              backgroundColor: p.primary,
                              foregroundColor: p.onPrimary,
                              minimumSize: const Size(0, IgongoTouch.minimum),
                              padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.md),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(IgongoRadius.md)),
                            ),
                            child: Text('View dish', style: text.labelMedium?.copyWith(color: p.onPrimary)),
                          ),
                        ],
                      ),
                    ],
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
