// The "Your details" card on the review step: the kitchen notes, the allergies
// and the promo code the guest types, the "Apply" button that asks the server for
// the price with the code, the quoted total, and the points switch when the
// programme is on. The card holds no state; the review step owns the fields.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/format/ugx.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/button/igongo_button.dart';
import '../../../../../shared/ui/field/igongo_field.dart';
import '../../../../m57_loyalty/points/presentation/points_use_switch.dart';
import '../../../domain/order_quote.dart';
import '../checkout_section_card.dart';

/// The details card: notes, allergies, promo code, the quoted total and the points switch.
class OrderDetailsCard extends StatelessWidget {
  /// Creates the card.
  const OrderDetailsCard({
    super.key,
    required this.notes,
    required this.allergies,
    required this.promo,
    required this.quote,
    required this.usePoints,
    required this.onApply,
    required this.onPoints,
  });

  /// Kitchen notes the guest types.
  final TextEditingController notes;

  /// Allergies the guest types.
  final TextEditingController allergies;

  /// The promo or voucher code the guest types.
  final TextEditingController promo;

  /// The server's quote with the code, or null until "Apply" is tapped.
  final OrderQuote? quote;

  /// Whether the guest spends points on this order.
  final bool usePoints;

  /// Called when the guest taps "Apply" to price the order with the code.
  final VoidCallback onApply;

  /// Called when the guest flips the points switch.
  final ValueChanged<bool> onPoints;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final q = quote;
    return CheckoutSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your details', style: context.text.titleMedium),
          const SizedBox(height: IgongoSpace.sm),
          // The kitchen notes and allergies go to the kitchen with the order.
          IgongoField(label: 'Notes for the kitchen', controller: notes),
          const SizedBox(height: IgongoSpace.sm),
          IgongoField(label: 'Allergies', controller: allergies),
          const SizedBox(height: IgongoSpace.sm),
          // The promo code is priced by the server when "Apply" is tapped; the app never works out a discount.
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: IgongoField(label: 'Promo or voucher code', controller: promo)),
              const SizedBox(width: IgongoSpace.sm),
              IgongoButton(label: 'Apply', variant: ButtonVariant.secondary, onPressed: onApply),
            ],
          ),
          if (q != null) ...[
            const SizedBox(height: IgongoSpace.sm),
            Text(
              [
                if (q.discount > 0) '${q.promoLabel ?? 'Code'}: −${ugx(q.discount)}',
                if (q.deliveryFee > 0) 'Delivery ${ugx(q.deliveryFee)}',
                if (q.containerFee > 0) 'Container ${ugx(q.containerFee)}',
                'Total ${ugx(q.total)}',
              ].join(' · '),
              style: context.text.titleSmall?.copyWith(color: palette.primary),
            ),
            // The points switch appears once the order is priced, and only while the programme is on.
            PointsUseSwitch(total: q.total, on: usePoints, onChanged: onPoints),
          ],
        ],
      ),
    );
  }
}
