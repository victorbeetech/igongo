// The bottom bar of the delivery step: the items total with the delivery
// charge on the right, then the main "Deliver to this location" button and
// the Safe Dine line underneath.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/button/igongo_button.dart';

/// The sticky bottom bar of the delivery step.
class DeliveryLocationBottomBar extends StatelessWidget {
  /// Creates the bar. [itemsTotalLabel] is the formatted total, and [canContinue] turns the button on.
  const DeliveryLocationBottomBar({
    super.key,
    required this.itemCount,
    required this.itemsTotalLabel,
    required this.deliveryLabel,
    required this.canContinue,
    required this.onContinue,
  });

  /// How many dishes are in the basket, for the label.
  final int itemCount;

  /// The formatted items total, such as "UGX 24,000".
  final String itemsTotalLabel;

  /// The delivery charge text, such as "Free delivery" or "Delivery UGX 5,000".
  final String deliveryLabel;

  /// Whether the guest has chosen a place and the button should work.
  final bool canContinue;

  /// Called when the guest taps the button.
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, IgongoSpace.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Step 1: the total on the left, the delivery charge on the right.
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: 'Items total ($itemCount ${itemCount == 1 ? 'item' : 'items'}): '),
                        TextSpan(text: itemsTotalLabel, style: context.text.titleSmall),
                      ],
                    ),
                    style: context.text.bodySmall,
                  ),
                ),
                Text(deliveryLabel, style: context.text.labelMedium?.copyWith(color: palette.success)),
              ],
            ),
            const SizedBox(height: IgongoSpace.sm),
            // Step 2: the main button, disabled until a place is chosen.
            IgongoButton(
              label: 'Deliver to this location',
              icon: Icons.arrow_forward,
              expand: true,
              onPressed: canContinue ? onContinue : null,
            ),
            const SizedBox(height: IgongoSpace.xs),
            // Step 3: the safe-dine line under the button.
            Text(
              'Step 1 of 3: Igongo Safe Dine Guarantee',
              style: context.text.labelSmall?.copyWith(color: palette.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
