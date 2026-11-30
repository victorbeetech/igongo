// Step 3 of checkout: review the order before it is placed, laid out as the
// design: an order-ready card with the place button, the destination card, the
// payment card, the guest's details (notes, allergies, promo code and points),
// the selected dishes, the order summary, and a sticky bottom bar with the total
// and the same button. The choices come from the checkout form and draft; the
// order is placed by placeCheckoutOrder.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/format/request_key.dart';
import '../../../../../shared/format/ugx.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/button/igongo_button.dart';
import '../../../../../shared/ui/text/limited_text.dart';
import '../../../../../shared/ui/toast/igongo_toast.dart';
import '../../../application/checkout_body.dart';
import '../../../application/checkout_draft_provider.dart';
import '../../../application/checkout_form_provider.dart';
import '../../../application/orders_providers.dart';
import '../../../domain/checkout_form.dart';
import '../../../domain/order_quote.dart';
import '../checkout_app_bar.dart';
import '../checkout_section_card.dart';
import '../delivery_location/checkout_three_step_indicator.dart';
import 'order_details_card.dart';
import 'place_checkout_order.dart';

/// The review and place-order step. It reads the draft and the form; the guest's
/// details (notes, allergies, promo code) are typed here and priced on "Apply".
class ReviewOrderScreen extends ConsumerStatefulWidget {
  /// Creates the step. [payLater] is true when the guest pays on delivery, so no payment is chosen here.
  const ReviewOrderScreen({super.key, required this.payLater});

  /// True when the guest pays on delivery, so no payment choice is needed.
  final bool payLater;

  @override
  ConsumerState<ReviewOrderScreen> createState() => _ReviewOrderScreenState();
}

class _ReviewOrderScreenState extends ConsumerState<ReviewOrderScreen> {
  /// Kitchen notes the guest types here.
  final _notes = TextEditingController();

  /// Allergies the guest types here.
  final _allergies = TextEditingController();

  /// The promo code the guest types here.
  final _promo = TextEditingController();

  /// This checkout's key: the same order comes back if "Place your order" is tapped twice.
  final _requestKey = newRequestKey();

  /// True while the order is being sent (the button shows "PLACING ORDER...").
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Step 1: the typed details start from what the form already holds (empty on a new checkout).
    final form = ref.read(checkoutFormProvider);
    _notes.text = form.notes;
    _allergies.text = form.allergies;
    _promo.text = form.promoCode;
  }

  @override
  void dispose() {
    _notes.dispose();
    _allergies.dispose();
    _promo.dispose();
    super.dispose();
  }

  /// Saves the typed notes, allergies and promo code into the form.
  void _saveDetails() {
    ref
        .read(checkoutFormProvider.notifier)
        .edit((f) => f.copyWith(notes: _notes.text, allergies: _allergies.text, promoCode: _promo.text));
  }

  /// Asks the server for the price with the promo code, and shows the quoted total.
  Future<void> _applyCode() async {
    // Step 1: keep the typed details, then ask for the price.
    _saveDetails();
    final draft = ref.read(checkoutDraftProvider);
    if (draft == null) return;
    try {
      final quote = await ref.read(ordersApiProvider).quote(checkoutBody(draft, ref.read(checkoutFormProvider)));
      if (!mounted) return;
      ref.read(checkoutQuoteProvider.notifier).set(quote);
    } on Exception catch (e) {
      // Step 2: the price is unknown until the code works; the guest sees why.
      if (!mounted) return;
      ref.read(checkoutQuoteProvider.notifier).clear();
      showIgongoToast(context, '$e');
    }
  }

  /// Places the order: busy while it is sent, then the checkout closes (see placeCheckoutOrder).
  Future<void> _place() async {
    _saveDetails();
    setState(() => _busy = true);
    try {
      await placeCheckoutOrder(context, ref, requestKey: _requestKey);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Where the order goes, as the destination card reads it, from the order type and its details.
  String _destination(CheckoutForm form) => switch (form.type) {
    'delivery' => form.delivery?.place ?? '',
    'room_service' => 'Room ${form.place.trim()}',
    'dine_in' => 'Table ${form.place.trim()}',
    'takeaway' => 'Takeaway pickup',
    _ => form.arriveAt == null ? 'As soon as possible' : TimeOfDay.fromDateTime(form.arriveAt!).format(context),
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final draft = ref.watch(checkoutDraftProvider);
    final form = ref.watch(checkoutFormProvider);
    final quote = ref.watch(checkoutQuoteProvider);
    final zones = ref.watch(zonesProvider).valueOrNull ?? const [];
    final lines = draft?.lines ?? const [];
    // Step 1: the button works only when there is a basket and a way to pay.
    final canPlace = lines.isNotEmpty && (widget.payLater || form.payment != null) && !_busy;
    final total = quote?.total ?? draft?.subtotal ?? 0;
    final minutes = zones.where((z) => z.zone == form.delivery?.zone).firstOrNull?.minutes ?? 0;
    return Scaffold(
      backgroundColor: palette.background,
      appBar: const CheckoutAppBar(title: 'Review & Itinerary Summary'),
      bottomNavigationBar: _PlaceBar(total: total, canPlace: canPlace, busy: _busy, onPlace: _place),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.sm, IgongoSpace.lg, IgongoSpace.lg),
        children: [
          // Step 2: the three-step indicator, on the last step.
          const CheckoutThreeStepIndicator(currentStep: 3, names: ['1. Location', '2. Payment', '3. Place Order']),
          const SizedBox(height: IgongoSpace.lg),
          // Step 3: the order-ready card with the total and the place button.
          _ReadyCard(total: total, canPlace: canPlace, busy: _busy, onPlace: _place),
          const SizedBox(height: IgongoSpace.md),
          // Step 4: where it goes, and how long it takes.
          _DestinationCard(place: _destination(form), minutes: minutes),
          const SizedBox(height: IgongoSpace.md),
          // Step 5: how it is paid.
          _PaymentCard(
            name: widget.payLater ? 'Pay on delivery' : (form.paymentLabel ?? form.payment?.method ?? 'Not chosen yet'),
            phone: widget.payLater ? null : form.payment?.phone,
          ),
          const SizedBox(height: IgongoSpace.md),
          // Step 6: the guest's notes, allergies, promo code and points.
          OrderDetailsCard(
            notes: _notes,
            allergies: _allergies,
            promo: _promo,
            quote: quote,
            usePoints: form.usePoints,
            onApply: _applyCode,
            onPoints: (v) => ref.read(checkoutFormProvider.notifier).edit((f) => f.copyWith(usePoints: v)),
          ),
          const SizedBox(height: IgongoSpace.md),
          // Step 7: the dishes the guest is ordering.
          for (final line in lines) ...[
            _DishCard(name: line.name, quantity: line.quantity, lineTotal: line.lineTotal),
            const SizedBox(height: IgongoSpace.md),
          ],
          // Step 8: the summary from the server's quote; its lines show only when it is known.
          _SummaryCard(draft: draft, quote: quote, payable: widget.payLater ? null : (form.paymentLabel ?? form.payment?.method)),
          const SizedBox(height: IgongoSpace.md),
        ],
      ),
    );
  }
}

/// The order-ready card: a label, the total, a "Fast prep" pill and the place button.
class _ReadyCard extends StatelessWidget {
  /// Creates the card.
  const _ReadyCard({required this.total, required this.canPlace, required this.busy, required this.onPlace});

  /// The total the guest pays, in whole shillings.
  final int total;

  /// Whether the place button works.
  final bool canPlace;

  /// Whether the order is being sent.
  final bool busy;

  /// Called when the button is tapped.
  final VoidCallback onPlace;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CheckoutSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('ORDER READY', style: context.text.labelSmall?.copyWith(color: palette.textMuted)),
              ),
              _Pill(text: 'Fast Prep', color: palette.success),
            ],
          ),
          const SizedBox(height: IgongoSpace.xs),
          Text(ugx(total), style: context.text.headlineSmall?.copyWith(fontFamily: IgongoFonts.brand)),
          const SizedBox(height: IgongoSpace.md),
          IgongoButton(
            label: busy ? 'PLACING ORDER...' : 'PLACE YOUR ORDER',
            icon: Icons.arrow_forward,
            expand: true,
            onPressed: canPlace ? onPlace : null,
          ),
          const SizedBox(height: IgongoSpace.sm),
          // The agreement under the button, as the design words it.
          Text(
            'By placing your order, you agree to Igongo Country Hotel resort policies.',
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(color: palette.textMuted),
          ),
        ],
      ),
    );
  }
}

/// The destination card: the place the guest chose and the usual time on the road.
class _DestinationCard extends StatelessWidget {
  /// Creates the card.
  const _DestinationCard({required this.place, required this.minutes});

  /// The place words the rider reads.
  final String place;

  /// The usual minutes on the road, or zero when unknown.
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CheckoutSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardHeader(icon: Icons.bed_outlined, title: 'Resort Destination', action: 'CHANGE'),
          const SizedBox(height: IgongoSpace.sm),
          // The place and its arrival time, in a tinted box.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(IgongoSpace.md),
            decoration: BoxDecoration(color: palette.surfaceAlt, borderRadius: BorderRadius.circular(IgongoRadius.md)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on_outlined, size: 18, color: palette.primary),
                    const SizedBox(width: IgongoSpace.xs),
                    Expanded(
                      child: LimitedText(
                        place,
                        maxLines: 2,
                        style: context.text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                if (minutes > 0) ...[
                  const SizedBox(height: IgongoSpace.xs),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 18, color: palette.success),
                      const SizedBox(width: IgongoSpace.xs),
                      Text(
                        'Est. arrival: $minutes mins',
                        style: context.text.bodySmall?.copyWith(color: palette.success),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The payment card: the method's badge, its name and the phone its prompt goes to.
/// A card header: a round icon, the title, and an action word on the right.
class _CardHeader extends StatelessWidget {
  /// Creates the header.
  const _CardHeader({required this.icon, required this.title, required this.action});

  /// The icon in the round badge.
  final IconData icon;

  /// The card's title.
  final String title;

  /// The word on the right, such as CHANGE.
  final String action;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: palette.primary.withValues(alpha: 0.08), shape: BoxShape.circle),
          child: Icon(icon, size: 18, color: palette.primary),
        ),
        const SizedBox(width: IgongoSpace.sm),
        Expanded(child: Text(title, style: context.text.titleSmall)),
        Text(action, style: context.text.labelSmall?.copyWith(color: palette.primary)),
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  /// Creates the card.
  const _PaymentCard({required this.name, required this.phone});

  /// The method's display name, or the pay-later text.
  final String name;

  /// The phone the approval prompt goes to, when the method uses one.
  final String? phone;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final letter = name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
    return CheckoutSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardHeader(icon: Icons.payments_outlined, title: 'Payment Method', action: 'CHANGE'),
          const SizedBox(height: IgongoSpace.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(IgongoSpace.md),
            decoration: BoxDecoration(color: palette.surfaceAlt, borderRadius: BorderRadius.circular(IgongoRadius.md)),
            child: Row(
              children: [
                // The method's first letter in a tinted tile, in place of its logo.
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(IgongoRadius.md),
                  ),
                  child: Text(letter, style: context.text.titleSmall?.copyWith(color: palette.primary)),
                ),
                const SizedBox(width: IgongoSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: context.text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                      if (phone != null && phone!.isNotEmpty)
                        Text(phone!, style: context.text.bodySmall?.copyWith(color: palette.textMuted)),
                    ],
                  ),
                ),
                // A check mark for the chosen method, as the design shows.
                Icon(Icons.verified_outlined, size: 18, color: palette.success),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The dish card: the dish name, its quantity and its line total.
class _DishCard extends StatelessWidget {
  /// Creates the card.
  const _DishCard({required this.name, required this.quantity, required this.lineTotal});

  /// The dish name.
  final String name;

  /// How many of the dish.
  final int quantity;

  /// The price of this line, in whole shillings.
  final int lineTotal;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CheckoutSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Selected Dish', style: context.text.titleSmall)),
              Text(
                '$quantity ${quantity == 1 ? 'item' : 'items'}',
                style: context.text.labelSmall?.copyWith(color: palette.textMuted),
              ),
            ],
          ),
          const SizedBox(height: IgongoSpace.sm),
          Row(
            children: [
              Expanded(child: LimitedText(name, maxLines: 2, style: context.text.titleSmall)),
              const SizedBox(width: IgongoSpace.sm),
              Text(ugx(lineTotal), style: context.text.titleSmall?.copyWith(color: palette.primary)),
            ],
          ),
        ],
      ),
    );
  }
}

/// The order summary card: the subtotal, discount, delivery, container, the VAT already inside, and the total.
class _SummaryCard extends StatelessWidget {
  /// Creates the card.
  const _SummaryCard({required this.draft, required this.quote, this.payable});

  /// The order under checkout, for the subtotal before a quote.
  final CheckoutDraft? draft;

  /// The server's price, or null until it is quoted.
  final OrderQuote? quote;

  /// The payment method's name, shown under the total, or null when none is chosen.
  final String? payable;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final q = quote;
    final subtotal = q?.subtotal ?? draft?.subtotal ?? 0;
    return CheckoutSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order Summary', style: context.text.titleSmall),
          const SizedBox(height: IgongoSpace.sm),
          _Line(label: 'Items subtotal', value: ugx(subtotal)),
          if (q != null && q.discount > 0) _Line(label: 'Discount', value: '- ${ugx(q.discount)}'),
          if (q != null)
            _Line(
              label: 'Resort Delivery Fee',
              value: q.deliveryFee == 0 ? 'Complimentary' : ugx(q.deliveryFee),
              valueColor: q.deliveryFee == 0 ? palette.success : null,
            ),
          if (q != null && q.containerFee > 0) _Line(label: 'Container', value: ugx(q.containerFee)),
          if (q != null) _Line(label: 'Taxes (18% VAT included)', value: ugx(q.tax), muted: true),
          const SizedBox(height: IgongoSpace.xs),
          Divider(color: palette.border, height: 1),
          const SizedBox(height: IgongoSpace.sm),
          Row(
            children: [
              Expanded(child: Text('Order total', style: context.text.titleSmall)),
              Text(
                ugx(q?.total ?? subtotal),
                style: context.text.titleMedium?.copyWith(fontFamily: IgongoFonts.brand, color: palette.primary),
              ),
            ],
          ),
          if (payable != null)
            Padding(
              padding: const EdgeInsets.only(top: IgongoSpace.xs),
              child: Text('Payable via $payable', style: context.text.bodySmall?.copyWith(color: palette.textMuted)),
            ),
          if (q == null)
            Padding(
              padding: const EdgeInsets.only(top: IgongoSpace.xs),
              child: Text(
                'Delivery fee is confirmed when you place the order.',
                style: context.text.bodySmall?.copyWith(color: palette.textMuted),
              ),
            ),
        ],
      ),
    );
  }
}

/// One label and value line in the summary.
class _Line extends StatelessWidget {
  /// Creates the line.
  const _Line({required this.label, required this.value, this.valueColor, this.muted = false});

  /// The label on the left.
  final String label;

  /// The value on the right.
  final String value;

  /// An optional colour for the value.
  final Color? valueColor;

  /// True to show the whole line in the muted text colour.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = muted ? palette.textMuted : valueColor;
    return Padding(
      padding: const EdgeInsets.only(bottom: IgongoSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: context.text.bodySmall?.copyWith(color: palette.textMuted)),
          ),
          Text(value, style: context.text.bodySmall?.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// A small rounded pill, such as "Fast prep".
class _Pill extends StatelessWidget {
  /// Creates the pill.
  const _Pill({required this.text, required this.color});

  /// The pill's text.
  final String text;

  /// The pill's colour.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(IgongoRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.sm, vertical: 2),
        child: Text(text, style: context.text.labelSmall?.copyWith(color: color)),
      ),
    );
  }
}

/// The sticky bottom bar: the total on the left and the place button on the right, as in the design.
class _PlaceBar extends StatelessWidget {
  /// Creates the bar.
  const _PlaceBar({required this.total, required this.canPlace, required this.busy, required this.onPlace});

  /// The total to show, in whole shillings.
  final int total;

  /// Whether the button works.
  final bool canPlace;

  /// Whether the order is being sent.
  final bool busy;

  /// Called when the button is tapped.
  final VoidCallback onPlace;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, IgongoSpace.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Total', style: context.text.labelSmall?.copyWith(color: palette.textMuted)),
                  Text(ugx(total), style: context.text.titleSmall),
                ],
              ),
            ),
            IgongoButton(
              label: busy ? 'PLACING...' : 'PLACE YOUR ORDER',
              icon: Icons.arrow_forward,
              onPressed: canPlace ? onPlace : null,
            ),
          ],
        ),
      ),
    );
  }
}
