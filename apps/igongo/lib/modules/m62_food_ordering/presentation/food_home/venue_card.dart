// One venue in the Resort Venues row: its picture (or a placeholder until it has
// one), an "open for app orders" tag over the picture, its name and the order-type
// tags (such as "Delivery"). Every value comes from the API; nothing is a
// placeholder. The chosen venue has a red edge. Tapping it shows that venue's menu.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';
import '../../../../shared/ui/photo/photo_slot.dart';

/// The width of one venue card in the Resort Venues row.
const double kVenueCardWidth = 176;

/// The height of every venue card, so all cards in the row match whatever the text.
const double kVenueCardHeight = 170;

/// A venue card for the Resort Venues row.
class VenueCard extends StatelessWidget {
  /// Creates the card.
  const VenueCard({
    super.key,
    required this.name,
    required this.detail,
    required this.badges,
    required this.selected,
    this.photo,
    this.onTap,
  });

  /// The venue's name.
  final String name;

  /// The tag shown over the picture, such as "Open for app orders".
  final String detail;

  /// Order-type words shown as small tags, such as "Dine-in".
  final List<String> badges;

  /// True for the venue shown on the Food tab.
  final bool selected;

  /// The picture's address or asset path, or null for the placeholder.
  final String? photo;

  /// Called when the card is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    // Step 1: the card frame; the chosen venue gets a red edge.
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: SizedBox(
        width: kVenueCardWidth,
        height: kVenueCardHeight,
        child: Material(
          color: p.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(IgongoRadius.lg),
            side: BorderSide(color: selected ? p.primary : p.border, width: selected ? 1.5 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step 2: the picture across the top, with the open-for-orders tag over its corner.
                Stack(
                  children: [
                    PhotoSlot(width: double.infinity, height: 80, asset: photo, icon: Icons.storefront_outlined),
                    Positioned(
                      top: IgongoSpace.xs,
                      left: IgongoSpace.xs,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: p.text.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(IgongoRadius.sm),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.xs, vertical: IgongoSpace.xxs),
                          child: Text(detail, style: text.labelSmall?.copyWith(color: p.surface)),
                        ),
                      ),
                    ),
                  ],
                ),
                // Step 3: the name, then the order-type tags under it; the tags wrap, and the card scrolls inside its fixed height.
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(IgongoSpace.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: p.text),
                        ),
                        const Spacer(),
                        if (badges.isNotEmpty)
                          Wrap(
                            spacing: IgongoSpace.xs,
                            runSpacing: IgongoSpace.xs,
                            children: [
                              for (final b in badges)
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: p.primaryContainer,
                                    borderRadius: BorderRadius.circular(IgongoRadius.pill),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: IgongoSpace.xs,
                                      vertical: IgongoSpace.xxs,
                                    ),
                                    child: Text(b, style: text.labelSmall?.copyWith(color: p.onPrimaryContainer)),
                                  ),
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
