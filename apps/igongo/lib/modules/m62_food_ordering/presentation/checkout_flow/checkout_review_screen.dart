// The review step ("Place your order"): what is ordered, where and when, how
// it is paid, the kitchen note, allergies and the promo code, then the
// server's bill. Placing the order sends one checkout key (so a double tap
// never orders twice), clears the cart, pays when money is due now, and opens
// the live tracker. Every amount is the server's.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';

import '../../../../shared/format/ugx.dart';
import '../../../../shared/payments/application/pay_and_wait.dart';
import '../../../../shared/payments/application/payments_providers.dart';
import '../../../../shared/payments/presentation/pay_sheet.dart';
import '../../../../shared/session/sign_in_first.dart';
import '../../../../shared/theme/theme.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/field/igongo_field.dart';
import '../../../../shared/ui/toast/igongo_toast.dart';
import '../../application/cart_controller.dart';
import '../../application/checkout_draft_controller.dart';
import '../../application/orders_providers.dart';
import '../../domain/cart_line.dart';
import '../../domain/cart_quote.dart';
import '../../domain/checkout_draft.dart';
import '../../domain/order.dart';
import '../../domain/order_stages.dart';
import '../../domain/order_type.dart';
import 'checkout_app_bar.dart';
import 'checkout_section_card.dart';
import 'checkout_step_bar.dart';
import 'order_tracking/order_tracking_screen.dart';

/// The review step, "Place your order" (step 3 of 3, or 2 when there is no payment step).
class CheckoutReviewScreen extends ConsumerStatefulWidget {
  /// Creates the screen; [step] is its number in the checkout's steps.
  const CheckoutReviewScreen({super.key, this.step = 3});

  /// This screen's step number, shown in the progress bar.
  final int step;

  @override
  ConsumerState<CheckoutReviewScreen> createState() => _CheckoutReviewScreenState();
}

class _CheckoutReviewScreenState extends ConsumerState<CheckoutReviewScreen> {
  /// The kitchen note, allergies and promo text, kept in step with the draft.
  final _notes = TextEditingController();
  final _allergies = TextEditingController();
  final _promo = TextEditingController();

  /// True while the order is being placed (and paid).
  bool _busy = false;

  /// True while the server prices the cart.
  bool _pricing = false;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(checkoutDraftProvider);
    _notes.text = draft.notes;
    _allergies.text = draft.allergies;
    _promo.text = draft.promo;
    // Step 1: price the cart now so the bill is the server's figure.
    WidgetsBinding.instance.addPostFrameCallback((_) => _price());
  }

  @override
  void dispose() {
    _notes.dispose();
    _allergies.dispose();
    _promo.dispose();
    super.dispose();
  }

  /// Asks the server for the bill with the current cart and code; a failure shows a message.
  Future<void> _price() async {
    final outlet = ref.read(cartProvider).outlet;
    final lines = ref.read(cartProvider).lines;
    if (outlet == null || lines.isEmpty) return;
    setState(() => _pricing = true);
    try {
      await ref.read(checkoutDraftProvider.notifier).price(outlet, lines);
    } on Exception catch (e) {
      if (mounted) showIgongoToast(context, '$e');
    } finally {
      if (mounted) setState(() => _pricing = false);
    }
  }

  /// Places the order, pays when money is due now, then opens the tracker.
  Future<void> _placeOrder() async {
    final cart = ref.read(cartProvider);
    final outlet = cart.outlet;
    if (outlet == null || cart.lines.isEmpty) return;
    // Step 1: the location step must be complete (it is checked again by the server).
    final draft = ref.read(checkoutDraftProvider);
    final problem = locationProblemOf(draft);
    if (problem != null) return showIgongoToast(context, problem);
    // Step 2: a visitor signs in first; the choices stay on screen.
    if (!signedInOrAsk(context, ref)) return;
    setState(() => _busy = true);
    try {
      // Step 3: place it with the checkout key; the API prices it again and applies the rules and the code.
      final order = await ref.read(ordersApiProvider).place({
        ...draft.toBody(outlet, cart.lines),
        'requestKey': draft.requestKey,
      });
      _afterPlaced(draft);
      // Step 4: money due now is paid with the chosen method, or the pay sheet when none was chosen.
      if (order.status == 'awaiting_payment' && order.owed > 0) await _payNow(order, draft, outlet);
      ref.invalidate(myOrdersProvider);
      if (!mounted) return;
      // Step 5: the live tracker replaces the checkout steps.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => OrderTrackingScreen(orderId: order.id)),
        (route) => route.isFirst,
      );
    } on Exception catch (e) {
      if (mounted) showIgongoToast(context, '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Clears the cart and remembers the delivery place, once the order is placed.
  void _afterPlaced(CheckoutDraft draft) {
    ref.read(cartProvider.notifier).clear();
    if (draft.type == 'delivery') ref.read(lastDeliveryProvider.notifier).set(draft.zone, draft.place.trim());
  }

  /// Pays [order] now: with the chosen method (waiting for the provider), or through the pay sheet.
  Future<void> _payNow(Order order, CheckoutDraft draft, String outlet) async {
    final method = draft.method;
    if (method == null) {
      // No method was chosen at the payment step: the shared pay sheet lets the guest pick one.
      if (mounted) {
        await showPaySheet(
          context,
          module: 'food-ordering',
          recordId: order.id,
          label: 'Order ${order.number}',
          owed: order.owed,
          outlet: outlet,
        );
      }
      return;
    }
    final payment = await payAndWait(
      ref.read(paymentsApiProvider),
      module: 'food-ordering',
      recordId: order.id,
      method: method,
      phone: draft.phone.isEmpty ? null : draft.phone,
    );
    if (!mounted) return;
    // Step 1: say how it went; a pending payment is finished on the phone and shown on the tracker.
    if (payment.status == 'succeeded') {
      showIgongoToast(context, 'Order ${order.number} paid');
    } else if (payment.status == 'failed') {
      showIgongoToast(context, payment.message ?? 'The payment did not go through. Pay on the tracker.');
    } else {
      showIgongoToast(context, 'Approve the payment on your phone. The tracker shows when it is paid.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final draft = ref.watch(checkoutDraftProvider);
    final cart = ref.watch(cartProvider);
    final quote = draft.quote;
    return Scaffold(
      backgroundColor: palette.background,
      appBar: const CheckoutAppBar(title: 'Review'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.sm, IgongoSpace.lg, IgongoSpace.xxl),
        children: [
          CheckoutStepBar(step: widget.step, stepName: 'Review & place order'),
          const SizedBox(height: IgongoSpace.lg),
          // Step 1: where and when, with a way back to change it.
          _WhereCard(draft: draft),
          const SizedBox(height: IgongoSpace.md),
          // Step 2: the items, from the cart.
          Text('Order items', style: context.text.titleMedium),
          const SizedBox(height: IgongoSpace.sm),
          if (cart.lines.isEmpty)
            const Text('Your cart is empty. Go back and pick a dish.')
          else
            for (final l in cart.lines) _LineCard(line: l),
          const SizedBox(height: IgongoSpace.md),
          // Step 3: the kitchen note, allergies and the promo code (Apply asks the server).
          CheckoutSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IgongoField(
                  label: 'Notes for the kitchen',
                  controller: _notes,
                  onChanged: (v) => ref.read(checkoutDraftProvider.notifier).setNotes(v),
                ),
                const SizedBox(height: IgongoSpace.sm),
                IgongoField(
                  label: 'Allergies',
                  controller: _allergies,
                  onChanged: (v) => ref.read(checkoutDraftProvider.notifier).setAllergies(v),
                ),
                const SizedBox(height: IgongoSpace.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: IgongoField(
                        label: 'Promo or voucher code',
                        controller: _promo,
                        onChanged: (v) => ref.read(checkoutDraftProvider.notifier).setPromo(v),
                      ),
                    ),
                    const SizedBox(width: IgongoSpace.sm),
                    IgongoButton(label: 'Apply', variant: ButtonVariant.secondary, onPressed: _pricing ? null : _price),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: IgongoSpace.md),
          // Step 4: the bill, from the server's price.
          _BillCard(quote: quote, pricing: _pricing),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(IgongoSpace.lg, 0, IgongoSpace.lg, IgongoSpace.md),
        child: IgongoButton(
          label: _busy ? 'Placing…' : 'Place your order  •  ${quote == null ? 'UGX —' : ugx(quote.total)}',
          icon: Icons.arrow_forward,
          expand: true,
          onPressed: _busy || cart.lines.isEmpty || quote == null ? null : _placeOrder,
        ),
      ),
    );
  }
}

/// Where and when the order goes, with a way back to change it.
class _WhereCard extends StatelessWidget {
  /// Creates the card for [draft].
  const _WhereCard({required this.draft});

  /// The guest's draft.
  final CheckoutDraft draft;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final type = draft.type ?? '';
    final at = draft.arriveAt;
    return CheckoutSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.place_outlined, color: palette.primary),
              const SizedBox(width: IgongoSpace.sm),
              Expanded(
                child: Text(orderTypeWords(type).toUpperCase(), style: context.text.labelSmall?.copyWith(color: palette.accent)),
              ),
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Change')),
            ],
          ),
          Text(placeWordsOf(type, draft.place.trim()), style: context.text.titleMedium),
          if (at != null)
            Text('Time: ${TimeOfDay.fromDateTime(at).format(context)}', style: context.text.bodyMedium)
          else
            Text('As soon as possible', style: context.text.bodyMedium),
        ],
      ),
    );
  }
}

/// One cart line as a card: name, quantity, the line's total and the guest's note on it.
class _LineCard extends StatelessWidget {
  /// Creates the card for [line].
  const _LineCard({required this.line});

  /// The line.
  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: IgongoSpace.sm),
      child: CheckoutSectionCard(
        padding: const EdgeInsets.all(IgongoSpace.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.name, style: context.text.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (line.notes != null)
                    Text(line.notes!, style: context.text.bodySmall?.copyWith(color: palette.textMuted), maxLines: 3, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: IgongoSpace.sm),
            Text('${line.quantity} × ${ugx(line.unitPrice)}', style: context.text.labelMedium),
          ],
        ),
      ),
    );
  }
}

/// The server's bill: food, code, delivery, container, total; a dash while pricing.
class _BillCard extends StatelessWidget {
  /// Creates the bill for [quote] (null while it is being priced).
  const _BillCard({required this.quote, required this.pricing});

  /// The server's price, or null.
  final CartQuote? quote;

  /// True while the server prices the cart.
  final bool pricing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    Widget row(String label, int value, {bool strong = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: IgongoSpace.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.text.bodyMedium)),
          Text(
            ugx(value),
            style: (strong ? context.text.titleMedium : context.text.bodyMedium)?.copyWith(
              color: strong ? palette.primary : null,
            ),
          ),
        ],
      ),
    );
    // A local copy, so the bill's rows can read it without a null check each time.
    final q = quote;
    return CheckoutSectionCard(
      child: pricing || q == null
          ? Text(pricing ? 'Pricing your order…' : 'The price appears here once it is worked out.', style: context.text.bodyMedium)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bill summary', style: context.text.titleMedium),
                const SizedBox(height: IgongoSpace.sm),
                row('Food', q.subtotal),
                if (q.discount > 0) row(q.promoLabel ?? 'Code', -q.discount),
                if (q.deliveryFee > 0) row('Delivery', q.deliveryFee),
                if (q.containerFee > 0) row('Container', q.containerFee),
                const Divider(height: IgongoSpace.lg),
                row('Total', q.total, strong: true),
                Text('Includes VAT (18%)', style: context.text.bodySmall?.copyWith(color: palette.textMuted)),
              ],
            ),
    );
  }
}
