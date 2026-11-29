// The red card at the top of the payment step: the amount due now, from the
// checkout draft's subtotal. Nothing here is sample data.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/format/ugx.dart';
import '../../../../../shared/theme/theme.dart';

/// The total amount due, in the brand red card.
class PaymentTotalCard extends StatelessWidget {
  /// Creates the card for [amount] whole shillings.
  const PaymentTotalCard({super.key, required this.amount});

  /// The amount due in whole shillings.
  final int amount;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.primary,
        borderRadius: BorderRadius.circular(IgongoRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(IgongoSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TOTAL AMOUNT DUE',
              style: context.text.labelMedium?.copyWith(color: palette.onPrimary),
            ),
            const SizedBox(height: IgongoSpace.xs),
            // Step 1: the amount, from the same subtotal the order is priced on.
            Text(
              ugx(amount),
              style: context.text.headlineSmall?.copyWith(color: palette.onPrimary, fontFamily: IgongoFonts.brand),
            ),
          ],
        ),
      ),
    );
  }
}
