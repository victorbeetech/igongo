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
          // Step 4: where it goes, when the order is for delivery.
          if (delivery != null) _Row(label: 'Deliver to', value: delivery!.place),
          // Step 5: how it is paid.
          _Row(
            label: 'Payment',
            value: payLater
                ? 'Pay on delivery'
                : (payment == null ? 'Not chosen yet' : (paymentLabel ?? payment!.method)),
          ),
          const SizedBox(height: IgongoSpace.md),
          // Step 6: the total the guest pays now.
          _Row(label: 'Total', value: ugx(draft?.subtotal ?? 0), strong: true),
          const SizedBox(height: IgongoSpace.xl),
          // Step 7: the main button, disabled until the order can be sent.
          IgongoButton(
            label: busy ? 'Placing order...' : 'Place order',
            icon: Icons.check,
            expand: true,
            onPressed: canPlace ? onPlace : null,
          ),
        ],
      ),
    );
  }
}

/// One label and value line in the review.
class _Row extends StatelessWidget {
  /// Creates the row.
  const _Row({required this.label, required this.value, this.strong = false});

  /// The label on the left, such as "Payment".
  final String label;

  /// The value on the right, or below it when long.
  final String value;

  /// True to show the value in the bold title style.
  final bool strong;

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
              child: LimitedText(
                value,
                maxLines: 2,
                style: strong ? context.text.titleMedium : context.text.bodyMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
