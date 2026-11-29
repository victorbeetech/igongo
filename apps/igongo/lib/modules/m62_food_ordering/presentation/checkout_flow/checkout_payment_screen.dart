// Step 2 of checkout (only when the server's rule asks for money before the
// order): the total due from the server's price, the pay methods the super
// admin switched on for food, and the phone for mobile money. The payment
// itself starts when the guest places the order on the review step.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';

import '../../../../shared/format/ugx.dart';
import '../../../../shared/payments/application/payments_providers.dart';
import '../../../../shared/payments/domain/pay_method.dart';
import '../../../../shared/theme/theme.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/field/igongo_field.dart';
import '../../../../shared/ui/toast/igongo_toast.dart';
import '../../application/cart_controller.dart';
import '../../application/checkout_draft_controller.dart';
import 'checkout_app_bar.dart';
import 'checkout_review_screen.dart';
import 'checkout_section_card.dart';
import 'checkout_step_bar.dart';

/// The payment step (step 2 of 3).
class CheckoutPaymentScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const CheckoutPaymentScreen({super.key});

  @override
  ConsumerState<CheckoutPaymentScreen> createState() => _CheckoutPaymentScreenState();
}

class _CheckoutPaymentScreenState extends ConsumerState<CheckoutPaymentScreen> {
  /// The phone number for mobile money, kept in step with the draft.
  final _phone = TextEditingController();

  /// True while the server prices the cart for the total due.
  bool _pricing = false;

  @override
  void initState() {
    super.initState();
    _phone.text = ref.read(checkoutDraftProvider).phone;
    // Step 1: price the cart now so the amount due is the server's figure.
    WidgetsBinding.instance.addPostFrameCallback((_) => _price());
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  /// Asks the server for the price; a failure shows a message and keeps the screen usable.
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

  /// Goes on to the review once a method is chosen (and its phone, for mobile money).
  void _continue(PayMethod? method) {
    if (method == null) return showIgongoToast(context, 'Choose how you will pay.');
    if (method.needsPhone && _phone.text.trim().isEmpty) {
      return showIgongoToast(context, 'Type the phone number that will pay.');
    }
    // Step 2: keep the choice on the draft; the payment starts when the order is placed.
    ref.read(checkoutDraftProvider.notifier).setPayment(method.method, phone: _phone.text.trim());
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CheckoutReviewScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final draft = ref.watch(checkoutDraftProvider);
    final outlet = ref.watch(cartProvider).outlet;
    final methods = ref.watch(payMethodsProvider((module: 'food-ordering', outlet: outlet)));
    // The chosen method is the draft's, or none yet.
    final chosen = methods.valueOrNull?.where((m) => m.method == draft.method && !m.preview).firstOrNull;
    final due = draft.quote?.total;
    return Scaffold(
      backgroundColor: palette.background,
      appBar: const CheckoutAppBar(title: 'Payment'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.sm, IgongoSpace.lg, IgongoSpace.xxl),
        children: [
          const CheckoutStepBar(step: 2, stepName: 'Payment'),
          const SizedBox(height: IgongoSpace.lg),
          // Step 1: the amount due, from the server's price.
          _AmountDue(amount: _pricing ? null : due, loading: _pricing),
          const SizedBox(height: IgongoSpace.lg),
          Text('Select payment channel', style: context.text.titleMedium),
          const SizedBox(height: IgongoSpace.sm),
          // Step 2: the methods; loading, empty and error states are each shown.
          if (methods.isLoading) const LinearProgressIndicator(),
          if (methods.hasError) const Text('Could not load the payment methods. Try again.'),
          if (methods.valueOrNull case final list? when list.isEmpty)
            const Text('No payment method is on yet. Ask the front desk to take payment.'),
          for (final m in methods.valueOrNull ?? const <PayMethod>[])
            Padding(
              padding: const EdgeInsets.only(bottom: IgongoSpace.sm),
              child: CheckoutSectionCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  // Preview gateways (no keys yet) are shown but cannot be chosen.
                  enabled: !m.preview,
                  selected: draft.method == m.method,
                  leading: Icon(
                    draft.method == m.method ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    color: draft.method == m.method ? palette.primary : palette.textMuted,
                  ),
                  onTap: m.preview
                      ? null
                      : () => ref.read(checkoutDraftProvider.notifier).setPayment(m.method, phone: draft.phone),
                  title: Text(m.name, style: context.text.titleSmall),
                  subtitle: Text(
                    m.preview
                        ? 'Preview: not connected yet'
                        : (m.needsPhone ? 'A prompt is sent to your phone' : 'Pay at the desk or to the waiter'),
                    style: context.text.bodySmall,
                  ),
                ),
              ),
            ),
          // Step 3: the phone for mobile money, when the chosen method needs one.
          if (chosen != null && chosen.needsPhone)
            IgongoField(
              label: 'Phone number that will pay',
              controller: _phone,
              keyboardType: TextInputType.phone,
              onChanged: (v) => ref.read(checkoutDraftProvider.notifier).setPayment(draft.method ?? '', phone: v.trim()),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(IgongoSpace.lg, 0, IgongoSpace.lg, IgongoSpace.md),
        child: IgongoButton(
          label: 'Continue to review',
          icon: Icons.arrow_forward,
          expand: true,
          onPressed: chosen == null ? null : () => _continue(chosen),
        ),
      ),
    );
  }
}

/// The amount due card: the server's total, or a dash while it is being priced.
class _AmountDue extends StatelessWidget {
  /// Creates the card for [amount] (null shows a dash).
  const _AmountDue({required this.amount, required this.loading});

  /// The total due in shillings, or null while unknown.
  final int? amount;

  /// True while the server is pricing the order.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(IgongoSpace.lg),
      decoration: BoxDecoration(color: palette.primary, borderRadius: BorderRadius.circular(IgongoRadius.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TOTAL AMOUNT DUE', style: context.text.labelSmall?.copyWith(color: palette.onPrimary)),
          const SizedBox(height: IgongoSpace.sm),
          Text(
            loading || amount == null ? 'UGX —' : ugx(amount!),
            style: context.text.headlineMedium?.copyWith(color: palette.onPrimary, fontFamily: IgongoFonts.brand),
          ),
          const SizedBox(height: IgongoSpace.xs),
          Text('Includes VAT (18%)', style: context.text.bodySmall?.copyWith(color: palette.onPrimary)),
        ],
      ),
    );
  }
}
