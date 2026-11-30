// One payment method from the Payments API as a selectable card. The chosen
// card for a method that asks for a phone shows a phone-number field. Methods
// still in preview are shown greyed out and cannot be picked.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/payments/domain/pay_method.dart';
import '../../../../../shared/theme/theme.dart';

/// A selectable card for one [PayMethod].
class PaymentMethodTile extends StatelessWidget {
  /// Creates the tile for [method].
  const PaymentMethodTile({
    super.key,
    required this.method,
    required this.selected,
    required this.onTap,
    required this.phoneField,
  });

  /// The method this tile stands for.
  final PayMethod method;

  /// Whether this method is the one chosen.
  final bool selected;

  /// Called when the card is tapped. Not called for preview methods.
  final VoidCallback onTap;

  /// The phone field, shown under the text when this method is chosen and needs a phone.
  final Widget? phoneField;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Step 1: a preview method is not payable, so it is dimmed and cannot be tapped.
    final enabled = !method.preview;
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(IgongoRadius.lg),
        side: BorderSide(color: selected ? palette.primary : palette.border, width: selected ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(IgongoRadius.lg),
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: Padding(
            padding: const EdgeInsets.all(IgongoSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Step 2: the radio, filled when chosen.
                    Icon(
                      selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: selected ? palette.primary : palette.textMuted,
                    ),
                    const SizedBox(width: IgongoSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(method.name, style: context.text.titleSmall),
                          const SizedBox(height: IgongoSpace.xs),
                          // Step 3: a line saying how this kind of method is paid.
                          Text(
                            _describe(method),
                            style: context.text.bodySmall?.copyWith(color: palette.textMuted),
                          ),
                        ],
                      ),
                    ),
                    // Step 4: a preview label for gateways whose keys are not saved yet.
                    if (method.preview)
                      Text('Preview', style: context.text.labelSmall?.copyWith(color: palette.textMuted)),
                  ],
                ),
                if (selected && phoneField != null) ...[
                  const SizedBox(height: IgongoSpace.md),
                  phoneField!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The words under a method's name, from its kind as the API sends it.
  static String _describe(PayMethod m) => switch (m.kind) {
    'prompt' => 'A prompt is sent to your phone',
    'redirect' => 'You are taken to a secure card page',
    'staff' => 'Paid at the desk or to the waiter',
    _ => '',
  };
}
