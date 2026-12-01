// Step 2 of checkout: choose how to pay. The payment methods are the ones the
// super admin has switched on for food, read live from the Payments API. The
// amount comes from the checkout draft. Nothing here is sample data.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/format/ugx.dart';
import '../../../../../shared/payments/application/payments_providers.dart';
import '../../../../../shared/payments/domain/pay_method.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/button/igongo_button.dart';
import '../../../application/checkout_draft_provider.dart';
import '../../../domain/payment_choice.dart';
import '../checkout_app_bar.dart';
import '../delivery_location/checkout_three_step_indicator.dart';
import 'payment_method_tile.dart';
import 'payment_total_card.dart';

/// The payment step. [onChoose] runs with the guest's choice when they continue.
class PaymentStepScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const PaymentStepScreen({super.key, required this.onChoose});

  /// Called with the chosen method and phone when the guest continues.
  final ValueChanged<PaymentChoice> onChoose;

  @override
  ConsumerState<PaymentStepScreen> createState() => _PaymentStepScreenState();
}

class _PaymentStepScreenState extends ConsumerState<PaymentStepScreen> {
  /// The phone number for a method that prompts the phone.
  final _phone = TextEditingController();

  /// The method the guest tapped, or null when none is chosen yet.
  String? _chosen;

  @override
  void dispose() {
    // Step 1: release the phone controller when the screen closes.
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final draft = ref.watch(checkoutDraftProvider);
    final amount = draft?.subtotal ?? 0;
    // Step 2: the methods depend on the outlet of the order under checkout.
    final methods = draft == null
        ? const AsyncValue<List<PayMethod>>.data([])
        : ref.watch(payMethodsProvider((module: 'food-ordering', outlet: draft.outlet)));
    return Scaffold(
      backgroundColor: palette.background,
      appBar: const CheckoutAppBar(title: 'Payment Selection'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.sm, IgongoSpace.lg, IgongoSpace.xxl),
        children: [
          // Step 1: progress, on the second step.
          const CheckoutThreeStepIndicator(currentStep: 2),
          const SizedBox(height: IgongoSpace.lg),
          PaymentTotalCard(amount: amount),
          const SizedBox(height: IgongoSpace.lg),
          Text('Select payment channel', style: context.text.titleMedium),
          const SizedBox(height: IgongoSpace.md),
          // Step 3: the methods, or the loading, empty and error states.
          ...methods.when(
            loading: () => [const Center(child: CircularProgressIndicator())],
            error: (e, _) => [
              Text('Could not load payment methods.', style: context.text.bodyMedium),
              const SizedBox(height: IgongoSpace.sm),
              IgongoButton(
                label: 'Try again',
                icon: Icons.refresh,
                onPressed: () => ref.invalidate(payMethodsProvider((module: 'food-ordering', outlet: draft?.outlet))),
              ),
            ],
            data: (list) => _methodCards(list),
          ),
          const SizedBox(height: IgongoSpace.md),
          Text(
            'Secure payment · Instant e-receipt',
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(color: palette.textMuted),
          ),
        ],
      ),
      bottomNavigationBar: methods.maybeWhen(
        data: (list) => _payBar(list, amount),
        orElse: () => null,
      ),
    );
  }

  /// One card per method, the chosen one with its phone field.
  List<Widget> _methodCards(List<PayMethod> list) {
    if (list.isEmpty) {
      return [
        Text(
          'No payment methods are switched on yet.',
          style: context.text.bodyMedium?.copyWith(color: context.palette.textMuted),
        ),
      ];
    }
    return [
      for (final m in list) ...[
        PaymentMethodTile(
          method: m,
          selected: _chosen == m.method,
          // Step 4: tapping a method chooses it.
          onTap: () => setState(() => _chosen = m.method),
          phoneField: m.needsPhone ? _phoneField() : null,
        ),
        const SizedBox(height: IgongoSpace.md),
      ],
    ];
  }

  /// The phone number field under a chosen method that prompts the phone.
  Widget _phoneField() {
    return TextField(
      controller: _phone,
      keyboardType: TextInputType.phone,
      onChanged: (_) => setState(() {}),
      decoration: const InputDecoration(hintText: 'Phone number'),
    );
  }

  /// The bottom bar: the pay button, which needs a method (and a phone where the method asks for one).
  Widget _payBar(List<PayMethod> list, int amount) {
    final method = list.where((m) => m.method == _chosen).firstOrNull;
    // Step 5: a method that prompts the phone needs a number before the guest can continue.
    final ready = method != null && (!method.needsPhone || _phone.text.trim().isNotEmpty);
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(IgongoSpace.lg, 0, IgongoSpace.lg, IgongoSpace.md),
      child: IgongoButton(
        label: 'Pay ${ugx(amount)}',
        icon: Icons.lock_outline,
        expand: true,
        onPressed: ready
            ? () => widget.onChoose(
                PaymentChoice(method: method.method, phone: method.needsPhone ? _phone.text.trim() : null),
              )
            : null,
      ),
    );
  }
}
