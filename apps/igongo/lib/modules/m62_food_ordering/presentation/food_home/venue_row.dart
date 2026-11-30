// The Resort Venues row: the heading, an "N active" badge in warm ochre, a Swipe
// hint when there is more than one venue, and the venues as a sliding row of
// cards (see venue_carousel.dart for the slide). The middle card is highlighted.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';
import 'venue_card.dart';
import 'venue_carousel.dart';

/// The heading, and the auto-sliding carousel of venue cards.
class VenueRow extends StatelessWidget {
  /// Creates the strip for [itemCount] venues, each built by [itemBuilder].
  const VenueRow({super.key, required this.itemCount, required this.itemBuilder});

  /// How many venues there are.
  final int itemCount;

  /// Builds one venue card; [highlighted] is true for the card in the middle.
  final VenueItemBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final n = itemCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Step 1: the heading, then the active-venue badge, then the Swipe hint on the right.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
          child: Row(
            children: [
              Flexible(
                child: Text(
                  'Resort venues',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w600, color: p.text),
                ),
              ),
              const SizedBox(width: IgongoSpace.xs),
              // Step 2: the count of venues taking app orders, in a warm ochre pill.
              DecoratedBox(
                decoration: BoxDecoration(
                  color: p.secondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(IgongoRadius.pill),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.xs, vertical: IgongoSpace.xxs),
                  child: Text('$n active', style: text.labelSmall?.copyWith(color: p.secondary)),
                ),
              ),
              const Spacer(),
              // Step 3: the Swipe hint, only when there is more than one venue to swipe to.
              if (n > 1) Text('Swipe', style: text.bodySmall?.copyWith(color: p.textMuted)),
            ],
          ),
        ),
        const SizedBox(height: IgongoSpace.sm),
        // Step 4: the venue cards, in a row of their fixed height.
        SizedBox(
          height: kVenueCardHeight,
          child: VenueCarousel(itemCount: n, itemBuilder: itemBuilder),
        ),
      ],
    );
  }
}
