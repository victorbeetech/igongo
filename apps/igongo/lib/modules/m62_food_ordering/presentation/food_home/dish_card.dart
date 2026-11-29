// One dish in the Food tab's grid, drawn to the approved design: the picture with
// the real prep time on its left corner and the dish's first tag (if it has one)
// on its right corner, then the name, the price, a View button and a full-width
// Order button. Both buttons open the dish's info page (the Dish Details screen),
// where options are picked and the order continues to checkout. Every value comes
// from the menu API; a missing prep time or tag is simply not shown.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';
import '../../../../shared/ui/photo/photo_slot.dart';

/// The picture's height on the card (design: 96 pixels).
const double kDishPhotoHeight = 96;

/// The card's inner padding (design: 10 pixels, between the card edge and its text).
const double kDishCardPadding = 10;

/// The height of the text area under the picture (name, price row and Order button with their spacing).
/// It is fixed so every card in the grid is the same size, whatever the name.
const double kDishBodyHeight = 124;

/// The height of the small buttons (View and Order), 28 pixels in the design.
const double kDishButtonHeight = 28;

/// A dish card for the Food tab's grid.
class DishCard extends StatelessWidget {
  /// Creates the card. [amount] is the price without the currency, such as "18,500".
  const DishCard({
    super.key,
    required this.name,
    required this.amount,
    required this.onOpen,
    this.prepLabel,
    this.tag,
    this.photo,
  });

  /// The dish's name.
  final String name;

  /// The price without the currency word, such as "18,500"; the currency "UGX" is shown before it.
  final String amount;

  /// The prep time shown on the picture's left corner, such as "15m"; null hides it.
  final String? prepLabel;

  /// The dish's first tag shown on the picture's right corner, such as "Popular"; null hides it.
  final String? tag;

  /// The picture's address or asset path, or null for the placeholder.
  final String? photo;

  /// Called by both the View and Order buttons (opens the dish's info page).
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    // Step 1: the card frame, a soft white tile with a thin border and a light shadow.
    // The whole card is also a tap target: tapping the picture or the name opens the same dish page.
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(IgongoRadius.lg),
        border: Border.all(color: p.border),
        boxShadow: [BoxShadow(color: p.text.withValues(alpha: 0.06), blurRadius: 4, offset: const Offset(0, 1))],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step 2: the picture with the two corner pills (prep time left, tag right).
            SizedBox(
              height: kDishPhotoHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PhotoSlot(
                    width: double.infinity,
                    height: kDishPhotoHeight,
                    asset: photo,
                    icon: Icons.restaurant_outlined,
                  ),
                  // Step 2a: the soft dark fade over the bottom of the picture, so the pills read.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0x80000000), Color(0x00000000)],
                      ),
                    ),
                  ),
                  if (prepLabel != null)
                    Positioned(
                      top: IgongoSpace.sm,
                      left: IgongoSpace.sm,
                      child: _CornerPill(
                        text: prepLabel!,
                        icon: Icons.timer_outlined,
                        iconColor: p.accent,
                        background: const Color(0x99000000),
                        foreground: const Color(0xFFFFFFFF),
                      ),
                    ),
                  if (tag != null)
                    Positioned(
                      top: IgongoSpace.sm,
                      right: IgongoSpace.sm,
                      child: _CornerPill(text: tag!, background: p.primary, foreground: p.onPrimary, bold: true),
                    ),
                ],
              ),
            ),
            // Step 3: the name, the price and the two buttons, in the design's order and gaps.
            SizedBox(
              height: kDishBodyHeight,
              child: Padding(
                padding: const EdgeInsets.all(kDishCardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: p.text),
                    ),
                    // Step 3a: the price row, with the currency small and the amount bold, and the View button on the right.
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                'UGX',
                                style: text.labelSmall?.copyWith(fontWeight: FontWeight.w500, color: p.primaryText),
                              ),
                              const SizedBox(width: IgongoSpace.xs),
                              Flexible(
                                child: Text(
                                  amount,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700, color: p.primaryText),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _SmallButton(label: 'View', icon: Icons.visibility_outlined, onPressed: onOpen, filled: false),
                      ],
                    ),
                    const SizedBox(height: IgongoSpace.sm),
                    // Step 3b: the full-width Order button in the brand red.
                    SizedBox(
                      width: double.infinity,
                      child: _SmallButton(label: 'Order', icon: Icons.add, onPressed: onOpen, filled: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small rounded pill on a picture's corner: optional icon, then the text.
class _CornerPill extends StatelessWidget {
  /// Creates the pill.
  const _CornerPill({
    required this.text,
    required this.background,
    required this.foreground,
    this.icon,
    this.iconColor,
    this.bold = false,
  });

  /// The pill's words.
  final String text;

  /// The icon before the words, if any.
  final IconData? icon;

  /// The icon's colour, if it has an icon.
  final Color? iconColor;

  /// The pill's fill colour.
  final Color background;

  /// The words' colour.
  final Color foreground;

  /// True for the bold tag style.
  final bool bold;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(IgongoRadius.pill)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: iconColor), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall?.copyWith(color: foreground, fontWeight: bold ? FontWeight.w600 : null),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A 28-pixel button: the outline "View" style, or the filled brand "Order" style.
class _SmallButton extends StatelessWidget {
  /// Creates the button.
  const _SmallButton({required this.label, required this.icon, required this.onPressed, required this.filled});

  /// The words on the button.
  final String label;

  /// The icon before the words.
  final IconData icon;

  /// Called when the button is tapped.
  final VoidCallback onPressed;

  /// True for the filled brand style, false for the outline style.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final style = context.text.labelSmall?.copyWith(fontWeight: FontWeight.w500);
    // Step 1: the button's colours depend on its style.
    final fg = filled ? p.onPrimary : p.textMuted;
    return SizedBox(
      height: kDishButtonHeight,
      child: Material(
        color: filled ? p.primary : p.surfaceAlt,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(IgongoRadius.md),
          side: filled ? BorderSide.none : BorderSide(color: p.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(IgongoRadius.md),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 13, color: fg),
                const SizedBox(width: 4),
                Text(label, style: style?.copyWith(color: fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
