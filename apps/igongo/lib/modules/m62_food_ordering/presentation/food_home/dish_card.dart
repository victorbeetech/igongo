// One dish in the Food tab's grid: the picture (a placeholder until the dish has
// one), a prep-time placeholder, the name, a star placeholder, a short
// description and the price. The whole card is one tap target and only opens
// the dish's info page, where options are picked and the dish is ordered. There
// is no cart button on a card. Prep time and stars are placeholders until the
// API provides them.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';
import '../../../../shared/ui/photo/photo_slot.dart';
import 'placeholder_value.dart';

/// The picture's height on every dish card, whatever the dish.
const double kDishPhotoHeight = 116;

/// The text area's height on every dish card, so all cards match whatever the name or description length.
const double kDishBodyHeight = 152;

/// The height of the name line area (room for two lines).
const double kDishNameHeight = 40;

/// The height of the description area (room for two lines).
const double kDishDescriptionHeight = 36;

/// A dish card for the Food tab's grid.
class DishCard extends StatelessWidget {
  /// Creates the card.
  const DishCard({super.key, required this.name, required this.price, this.description, this.photo, this.onOpen});

  /// The dish's name.
  final String name;

  /// The price as text, such as "UGX 5,000".
  final String price;

  /// A short line about the dish, if any.
  final String? description;

  /// The picture's address or asset path, or null for the placeholder.
  final String? photo;

  /// Called when the card is tapped (opens the dish's info page); null makes the card inert.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final line = description ?? '';
    // Step 1: the card frame with a soft edge; the whole card is one tap target.
    return Semantics(
      button: onOpen != null,
      label: '$name, $price',
      child: Opacity(
        opacity: onOpen == null ? 0.5 : 1,
        child: SizedBox(
          height: kDishPhotoHeight + kDishBodyHeight,
          child: Material(
            color: p.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(IgongoRadius.lg),
              side: BorderSide(color: p.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onOpen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Step 2: the picture, with the prep-time placeholder on its corner.
                  Stack(
                    children: [
                      PhotoSlot(
                        width: double.infinity,
                        height: kDishPhotoHeight,
                        asset: photo,
                        icon: Icons.restaurant_outlined,
                      ),
                      Positioned(
                        right: IgongoSpace.xs,
                        bottom: IgongoSpace.xs,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(IgongoRadius.sm),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: IgongoSpace.xs, vertical: IgongoSpace.xxs),
                            child: PlaceholderValue(icon: Icons.timer_outlined, text: '— min'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Step 3: name with a star placeholder, description, then the price.
                  // The text area has a fixed height, so the card keeps the same size whatever the text.
                  SizedBox(
                    height: kDishBodyHeight,
                    child: Padding(
                      padding: const EdgeInsets.all(IgongoSpace.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: kDishNameHeight,
                                  child: Text(
                                    name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: p.text),
                                  ),
                                ),
                              ),
                              const PlaceholderValue(icon: Icons.star_outline),
                            ],
                          ),
                          const SizedBox(height: IgongoSpace.xxs),
                          // The description keeps its space even when empty, so the cards line up.
                          SizedBox(
                            height: kDishDescriptionHeight,
                            child: Text(
                              line,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(color: p.textMuted),
                            ),
                          ),
                          const SizedBox(height: IgongoSpace.sm),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  price,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: p.primaryText),
                                ),
                              ),
                              // The chevron shows the card opens the dish; the card itself is the tap target.
                              Icon(Icons.chevron_right, size: 18, color: p.textMuted),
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
      ),
    );
  }
}
