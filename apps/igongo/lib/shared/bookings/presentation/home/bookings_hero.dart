// The Bookings banner: a red gradient card with the hotel's place and tag chips,
// the headline and its line, and the horn drawing. Every word comes from the
// super admin's settings; an empty value hides its line or chip.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import 'ankole_horn_painter.dart';

/// The banner card. [place] is the hotel address, [tag] the small tag, [title] and [subtitle] the words.
class BookingsHero extends StatelessWidget {
  /// Creates the banner from the settings' words (empty strings hide them).
  const BookingsHero({super.key, required this.place, required this.title, required this.subtitle, required this.tag});

  /// The hotel address for the place chip.
  final String place;

  /// The banner headline.
  final String title;

  /// The line under the headline.
  final String subtitle;

  /// The tag chip, such as the hotel's theme.
  final String tag;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg, vertical: IgongoSpace.sm),
      child: Container(
        // Step 1: the card is at least 170 tall and grows with large text.
        constraints: const BoxConstraints(minHeight: 170),
        padding: const EdgeInsets.all(IgongoSpace.lg),
        decoration: BoxDecoration(
          // The red gradient, from the lighter red at the top left to the deep red at the bottom right.
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [p.primary, p.primaryDark],
          ),
          borderRadius: BorderRadius.circular(IgongoRadius.lg),
          boxShadow: [BoxShadow(color: p.text.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Stack(
          children: [
            // Step 2: the horn drawing in the top right corner, behind the words.
            Positioned(
              top: IgongoSpace.xs,
              right: IgongoSpace.sm,
              child: IgnorePointer(
                child: SizedBox(
                  width: 96,
                  height: 96,
                  child: CustomPaint(painter: AnkoleHornPainter(color: p.onPrimary.withValues(alpha: 0.2))),
                ),
              ),
            ),
            // Step 3: the chips, then the headline and its line at the bottom.
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: IgongoSpace.md,
              children: [
                if (place.isNotEmpty || tag.isNotEmpty)
                  Wrap(
                    spacing: IgongoSpace.sm,
                    runSpacing: IgongoSpace.xs,
                    children: [
                      if (place.isNotEmpty) _BannerChip(icon: Icons.place_outlined, text: place, starred: false),
                      if (tag.isNotEmpty) _BannerChip(icon: Icons.star, text: tag, starred: true),
                    ],
                  ),
                if (title.isNotEmpty)
                  Text(
                    title,
                    style: context.text.headlineSmall?.copyWith(color: p.onPrimary, fontWeight: FontWeight.w700),
                  ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: context.text.bodySmall?.copyWith(color: p.onPrimary.withValues(alpha: 0.9)),
                  ),
                // Step 4: the three page dots of the design: the first is the long white pill, the others small and faint.
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: IgongoSpace.xs,
                  children: [
                    Container(
                      width: 20,
                      height: 6,
                      decoration: BoxDecoration(color: p.onPrimary, borderRadius: BorderRadius.circular(IgongoRadius.pill)),
                    ),
                    for (var i = 0; i < 2; i++)
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: p.onPrimary.withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A translucent chip on the banner: an icon and its words. A tag's star uses the gold accent.
class _BannerChip extends StatelessWidget {
  /// Creates the chip.
  const _BannerChip({required this.icon, required this.text, required this.starred});

  /// The icon before the words.
  final IconData icon;

  /// The words on the chip.
  final String text;

  /// True for the tag chip, whose icon is the gold star.
  final bool starred;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.sm, vertical: IgongoSpace.xs),
      decoration: BoxDecoration(
        color: p.onPrimary.withValues(alpha: starred ? 0.15 : 0.2),
        borderRadius: BorderRadius.circular(IgongoRadius.pill),
        border: Border.all(color: p.onPrimary.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: IgongoSpace.xs,
        children: [
          Icon(icon, size: 14, color: starred ? p.accent : p.onPrimary),
          // The words may wrap on a narrow phone rather than cut off.
          Flexible(
            child: Text(
              text,
              style: context.text.labelSmall?.copyWith(color: p.onPrimary, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
