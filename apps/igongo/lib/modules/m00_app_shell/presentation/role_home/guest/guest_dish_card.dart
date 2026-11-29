// One dish card in the "From our kitchen" row: a placeholder picture with a tag, a
// rating and a prep-time pill on it, then the dish name, a short description, and the
// price with an add button. The name, description and price come from the menu API;
// the tag, rating and prep time are placeholders until the functionality is wired.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/photo/guest_photo.dart';

/// A dish card. [onTap] is null for the placeholder cards, which open nothing.
class GuestDishCard extends StatelessWidget {
  /// Creates the card. [tag], [rating] and [prepTime] are placeholder words until wired.
  const GuestDishCard({
    super.key,
    required this.name,
    required this.description,
    required this.price,
    required this.tag,
    required this.rating,
    required this.prepTime,
    this.asset,
    this.onTap,
  });

  /// The dish's name.
  final String name;

  /// A short description (may be empty).
  final String description;

  /// The price, already formatted, such as "UGX 45,000".
  final String price;

  /// The tag on the picture's top left, such as "Best seller".
  final String tag;

  /// The rating shown on the picture's bottom left, such as "4.9 (184)".
  final String rating;

  /// The prep time shown on the picture's bottom right, such as "25 mins".
  final String prepTime;

  /// The demo picture's asset path, or null for the placeholder.
  final String? asset;

  /// Called when the card or its add button is tapped.
  final VoidCallback? onTap;

  /// The height every card has at standard text size, so the cards in a grid line up.
  static const _cardHeight = 306.0;

  /// The picture's height, in logical pixels.
  static const _pictureHeight = 200.0;

  /// The price-and-add-button row's height: the 48 pixel add button with 4 and 8 pixels of padding.
  static const _footerHeight = 60.0;

  /// The least height of the name and description block, so the price row sits at the card's foot
  /// at standard text size. Larger text makes the block taller and the card grows with it.
  static const _textMinHeight = _cardHeight - _pictureHeight - _footerHeight;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(IgongoRadius.lg);
    // Step 0: the width comes from the grid cell (the card fills it). The height is at least the
    // standard height, and grows when the text is larger, so nothing is cut off.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _cardHeight),
      child: Material(
        color: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: p.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step 1: the placeholder picture with its tag, rating and prep time on top.
              Stack(
                children: [
                  SizedBox(
                    height: _pictureHeight,
                    width: double.infinity,
                    child: GuestPhoto(asset: asset),
                  ),
                  Positioned(
                    top: IgongoSpace.sm,
                    left: IgongoSpace.sm,
                    child: _Pill(text: tag, fill: p.primary, ink: p.onPrimary),
                  ),
                  // Step 1b: the rating and prep time share the bottom edge; each can shrink
                  // on a narrow card, so the two never run past the picture.
                  Positioned(
                    bottom: IgongoSpace.sm,
                    left: IgongoSpace.sm,
                    right: IgongoSpace.sm,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: _Pill(
                            text: rating,
                            fill: p.surface,
                            ink: p.text,
                            icon: Icons.star,
                            iconColor: p.warning,
                          ),
                        ),
                        Flexible(
                          child: _Pill(text: prepTime, fill: p.text, ink: p.surface, icon: Icons.schedule),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Step 2: the name and a short description. It fills at least the standard space,
              // and takes more only when the text is larger, so the text is never cut off.
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _textMinHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(IgongoSpace.md, IgongoSpace.sm, IgongoSpace.md, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall?.copyWith(color: p.text, fontWeight: FontWeight.w700),
                      ),
                      if (description.isNotEmpty)
                        Text(
                          description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(color: p.textMuted),
                        ),
                    ],
                  ),
                ),
              ),
              // Step 3: the price on the left, the add button on the right. The space
              // above and below is kept small, so the text part has no empty gap.
              Padding(
                padding: const EdgeInsets.fromLTRB(IgongoSpace.md, IgongoSpace.xs, IgongoSpace.md, IgongoSpace.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        price,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium?.copyWith(color: p.primaryText, fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton.filled(
                      tooltip: 'Add $name',
                      onPressed: onTap,
                      style: IconButton.styleFrom(backgroundColor: p.primary, foregroundColor: p.onPrimary),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small rounded label on the dish picture, with an optional icon before its text.
class _Pill extends StatelessWidget {
  /// Creates the pill with its [text], fill and text colour [ink].
  const _Pill({required this.text, required this.fill, required this.ink, this.icon, this.iconColor});

  /// The words in the pill.
  final String text;

  /// The pill's background colour.
  final Color fill;

  /// The text (and icon) colour.
  final Color ink;

  /// An optional icon before the text.
  final IconData? icon;

  /// The icon's colour, when it should differ from [ink].
  final Color? iconColor;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(IgongoRadius.sm)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.sm, vertical: IgongoSpace.xxs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: IgongoSpace.md, color: iconColor ?? ink),
            const SizedBox(width: IgongoSpace.xxs),
          ],
          // Step 2: the words shrink to one line with an ellipsis if the card is narrow.
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall?.copyWith(color: ink, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ),
  );
}
