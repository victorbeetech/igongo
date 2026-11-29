// Step 3 of checkout: review the order before it is placed. It lists the dish
// lines, the delivery place and the payment method chosen on the earlier
// steps, the total, and the "Place order" button. The screen reads nothing
// itself: the caller passes the draft and the two choices in.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/format/ugx.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/button/igongo_button.dart';
import '../../../../../shared/ui/text/limited_text.dart';
import '../../../application/checkout_draft_provider.dart';
import '../../../domain/delivery_choice.dart';
import '../../../domain/order_quote.dart';
import '../../../domain/payment_choice.dart';
import '../checkout_app_bar.dart';
import '../delivery_location/checkout_three_step_indicator.dart';

/// The review and place-order step.
class ReviewOrderScreen extends StatelessWidget {
  /// Creates the screen. [onPlace] runs when the guest taps "Place order".
  const ReviewOrderScreen({
    super.key,
    required this.draft,
    required this.delivery,
    required this.payment,
    required this.paymentLabel,
    required this.onPlace,
    this.payLater = false,
    this.quote,
    this.deliveryMinutes = 0,
    this.busy = false,
  });

  /// The order under checkout, or null when there is none.
  final CheckoutDraft? draft;

  /// The delivery place from step 1, or null when the order is not for delivery.
  final DeliveryChoice? delivery;

  /// The payment choice from step 2, or null when none is chosen yet.
  final PaymentChoice? payment;

  /// The name of the chosen payment method, such as "MTN MoMo", for the review.
  final String? paymentLabel;

  /// Called when the guest taps the button.
  final VoidCallback onPlace;

  /// True while the order is being sent, so the button shows it is working.
  final bool busy;

  /// True when the guest pays on delivery, so no payment choice is needed here.
  final bool payLater;

  /// The server's price for this order (discount, fees, total), or null until it is quoted.
  final OrderQuote? quote;

  /// Usual minutes on the road for the chosen zone, or zero when the zone gives none.
  final int deliveryMinutes;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final lines = draft?.lines ?? const [];
    // Step 1: the button works only when there is a basket and a payment choice.
    final canPlace = lines.isNotEmpty && (payLater || payment != null) && !busy;
    return Scaffold(
      backgroundColor: palette.background,
      appBar: const CheckoutAppBar(title: 'Review your order'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.sm, IgongoSpace.lg, IgongoSpace.xxl),
        children: [
          // Step 2: the three-step indicator, on the last step.
          const CheckoutThreeStepIndicator(currentStep: 3),
          const SizedBox(height: IgongoSpace.lg),
          Text('Review your order', style: context.text.headlineSmall?.copyWith(fontFamily: IgongoFonts.brand)),
          const SizedBox(height: IgongoSpace.lg),
          // Step 3: the dishes, one row each, or a note when the basket is empty.
          if (lines.isEmpty)
            Text('Your basket is empty.', style: context.text.bodyMedium?.copyWith(color: palette.textMuted))
          else
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: IgongoSpace.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${line.quantity} x ', style: context.text.titleSmall),
                    // The dish name is at most two lines, with "more" when it is longer.
                    Expanded(child: LimitedText(line.name, maxLines: 2, style: context.text.titleSmall)),
                    const SizedBox(width: IgongoSpace.sm),
                    Text(ugx(line.unitPrice * line.quantity), style: context.text.bodyMedium),
                  ],
                ),
              ),
          const SizedBox(height: IgongoSpace.md),
          // Step 4: where it goes, and how long it takes, when the order is for delivery.
          if (delivery != null) _Row(label: 'Deliver to', value: delivery!.place),
          if (delivery != null && deliveryMinutes > 0) _Row(label: 'Est. arrival', value: '$deliveryMinutes mins'),
          // Step 5: how it is paid, with the method's first letter as its badge.
          _Row(
            label: 'Payment',
            value: payLater
                ? 'Pay on delivery'
                : (payment == null ? 'Not chosen yet' : (paymentLabel ?? payment!.method)),
            leading: payLater || payment == null ? null : _MethodBadge(name: paymentLabel ?? payment!.method),
          ),
          const SizedBox(height: IgongoSpace.md),
          // Step 6: the summary from the server's quote; the lines come only when it is known.
          ..._summaryRows(context),
          const SizedBox(height: IgongoSpace.xl),
          // Step 7: the main button, disabled until the order can be sent.
          IgongoButton(
            label: busy ? 'Placing order...' : 'Place your order',
            icon: Icons.arrow_forward,
            expand: true,
            onPressed: canPlace ? onPlace : null,
          ),
        ],
      ),
    );
  }
}

extension on ReviewOrderScreen {
  /// The summary rows: subtotal, discount, delivery, container and the total. Without a quote, only the subtotal and a note.
  List<Widget> _summaryRows(BuildContext context) {
    final palette = context.palette;
    final subtotal = draft?.subtotal ?? 0;
    final q = quote;
    if (q == null) {
      return [
        _Row(label: 'Subtotal', value: ugx(subtotal)),
        _Row(label: 'Total', value: ugx(subtotal), strong: true),
        Text(
          'Delivery fee is confirmed when you place the order.',
          style: context.text.bodySmall?.copyWith(color: palette.textMuted),
        ),
      ];
    }
    return [
      _Row(label: 'Subtotal', value: ugx(q.subtotal)),
      if (q.discount > 0) _Row(label: 'Discount', value: '- ${ugx(q.discount)}'),
      _Row(label: 'Delivery fee', value: q.deliveryFee == 0 ? 'Complimentary' : ugx(q.deliveryFee)),
      if (q.containerFee > 0) _Row(label: 'Container', value: ugx(q.containerFee)),
      const SizedBox(height: IgongoSpace.sm),
      _Row(label: 'Total', value: ugx(q.total), strong: true),
      // The tax is already in the prices: shown as a part of the total, not added.
      _Row(label: 'Includes VAT (18%)', value: ugx(q.tax)),
    ];
  }
}

/// A round badge with the first letter of a payment method's name.
class _MethodBadge extends StatelessWidget {
  /// Creates the badge for [name].
  const _MethodBadge({required this.name});

  /// The method's display name.
  final String name;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final letter = name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
    return CircleAvatar(
      radius: 12,
      backgroundColor: palette.primary,
      child: Text(letter, style: context.text.labelSmall?.copyWith(color: palette.onPrimary)),
    );
  }
}

/// One label and value line in the review.
class _Row extends StatelessWidget {
  /// Creates the row.
  const _Row({required this.label, required this.value, this.strong = false, this.leading});

  /// The label on the left, such as "Payment".
  final String label;

  /// The value on the right, or below it when long.
  final String value;

  /// True to show the value in the bold title style.
  final bool strong;

  /// An optional widget before the value, such as a payment badge.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: IgongoSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.text.labelMedium?.copyWith(color: palette.textMuted)),
          const SizedBox(width: IgongoSpace.md),
          // The value is at most two lines, with "more" when it is longer.
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: IgongoSpace.xs)],
                  Flexible(
                    child: LimitedText(
                      value,
                      maxLines: 2,
                      style: strong ? context.text.titleMedium : context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
