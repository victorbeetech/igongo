// One delivery place as a selectable card: a radio on the left, the place
// name with a small badge, a line of detail underneath, and the card is
// filled in the brand tint when selected.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/text/limited_text.dart';

/// A selectable delivery place card.
class DeliveryOptionTile extends StatelessWidget {
  /// Creates the card.
  const DeliveryOptionTile({
    super.key,
    required this.title,
    required this.detail,
    required this.selected,
    required this.onTap,
    this.badge,
    this.badgeIsPrice = false,
  });

  /// The place name, such as "Chalet 14 - Mugore Wing".
  final String title;

  /// The line under the name, such as the building or the fee.
  final String detail;

  /// Whether this place is the one the guest chose.
  final bool selected;

  /// Called when the guest taps the card.
  final VoidCallback onTap;

  /// A small badge after the name, such as "Default stay" (optional).
  final String? badge;

  /// True when [badge] is a price, so it uses the accent colour (optional).
  final bool badgeIsPrice;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(IgongoRadius.lg),
        side: BorderSide(color: selected ? palette.primary : palette.border, width: selected ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(IgongoRadius.lg),
        onTap: onTap,
        // Step 1: the whole card is the tap target, with a readable label for screen readers.
        child: Semantics(
          selected: selected,
          button: true,
          child: Padding(
            padding: const EdgeInsets.all(IgongoSpace.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step 2: the radio dot, filled when this place is chosen.
                Icon(
                  selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: selected ? palette.primary : palette.textMuted,
                ),
                const SizedBox(width: IgongoSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Step 3: the name, then its badge, wrapping on narrow phones.
                      Wrap(
                        spacing: IgongoSpace.sm,
                        runSpacing: IgongoSpace.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          // Step 3a: the name is at most two lines, with "more" when it is longer.
                          LimitedText(title, maxLines: 2, style: context.text.titleSmall),
                          if (badge != null) _Badge(text: badge!, isPrice: badgeIsPrice),
                        ],
                      ),
                      const SizedBox(height: IgongoSpace.xs),
                      // Step 4: the detail is at most three lines, with "more" when it is longer.
                      LimitedText(
                        detail,
                        maxLines: 3,
                        style: context.text.bodySmall?.copyWith(color: palette.textMuted),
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

/// A pill-shaped label after a place name.
class _Badge extends StatelessWidget {
  /// Creates the badge with [text].
  const _Badge({required this.text, required this.isPrice});

  /// The words in the badge.
  final String text;

  /// True for a price, which uses the success colour.
  final bool isPrice;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tint = isPrice ? palette.success : palette.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(IgongoRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.sm, vertical: 2),
        child: Text(text, style: context.text.labelSmall?.copyWith(color: tint, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
