// One Resort Experiences card: a picture area with the badge chip, then the name
// with its icon, a short line, and the price row. The picture is the placeholder
// (the super admin's card has no photo yet). Text ellipsises on small phones.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import '../../domain/resort_experience.dart';
import 'experience_style.dart';

/// One card from the super admin's Resort Experiences list.
class ExperienceTile extends StatelessWidget {
  /// Creates the card for [experience]; [onTap] opens it (null leaves it still).
  const ExperienceTile({super.key, required this.experience, this.onTap});

  /// What the card shows.
  final ResortExperience experience;

  /// Called when the card is pressed.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(IgongoRadius.lg);
    // Step 1: the card is one screen-reader item, named by its title.
    return Semantics(
      label: experience.title,
      excludeSemantics: true,
      button: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: radius,
            border: Border.all(color: p.border),
            boxShadow: [BoxShadow(color: p.text.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Step 2: the picture area (112 pixels tall, as on the design) with its badge chip in the top left.
                SizedBox(
                  height: 112,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(
                        color: p.surfaceAlt,
                        child: Center(child: Icon(experienceIcon(experience.icon), size: 28, color: p.textMuted)),
                      ),
                      if (experience.badge.isNotEmpty)
                        Positioned(
                          top: IgongoSpace.sm,
                          left: IgongoSpace.sm,
                          child: _Badge(text: experience.badge, fill: experienceBadgeColour(p, experience.icon)),
                        ),
                    ],
                  ),
                ),
                // Step 3: the name and its line, then the price row; the body grows with its text, so nothing is cut off.
                Padding(
                  padding: const EdgeInsets.all(IgongoSpace.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: IgongoSpace.sm,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: IgongoSpace.xxs,
                        children: [
                          Row(
                            spacing: IgongoSpace.xs,
                            children: [
                              Icon(experienceIcon(experience.icon), size: 14, color: p.primaryText),
                              Expanded(
                                child: Text(
                                  experience.title,
                                  style: context.text.labelLarge?.copyWith(color: p.text, fontWeight: FontWeight.w700),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          if (experience.subtitle.isNotEmpty)
                            Text(
                              experience.subtitle,
                              style: context.text.labelSmall?.copyWith(color: p.textMuted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                      if (experience.priceLabel.isNotEmpty || experience.priceText.isNotEmpty)
                        _PriceRow(label: experience.priceLabel, price: experience.priceText),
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

/// The price row: the label on the left and the price in bold red on the right, above a soft divider.
class _PriceRow extends StatelessWidget {
  /// Creates the row.
  const _PriceRow({required this.label, required this.price});

  /// The word before the price (may be empty).
  final String label;

  /// The price text (may be empty).
  final String price;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.only(top: IgongoSpace.sm),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: Row(
        children: [
          if (label.isNotEmpty) Text(label, style: context.text.labelSmall?.copyWith(color: p.textMuted), maxLines: 1),
          const Spacer(),
          // The price is always shown in full: on a narrow phone it wraps onto a second line rather than being cut off.
          Flexible(
            child: Text(
              price,
              style: context.text.labelMedium?.copyWith(color: p.primaryText, fontWeight: FontWeight.w700),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

/// The small chip on the picture: white words on a coloured pill.
class _Badge extends StatelessWidget {
  /// Creates the badge.
  const _Badge({required this.text, required this.fill});

  /// The badge words.
  final String text;

  /// The pill's colour (from the theme, by kind).
  final Color fill;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      constraints: const BoxConstraints(maxWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.sm, vertical: IgongoSpace.xxs),
      decoration: BoxDecoration(
        color: fill.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(IgongoRadius.pill),
      ),
      child: Text(
        text,
        style: context.text.labelSmall?.copyWith(color: p.onPrimary, fontWeight: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
