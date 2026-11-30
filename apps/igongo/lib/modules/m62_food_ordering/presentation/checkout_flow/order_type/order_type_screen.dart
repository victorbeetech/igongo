// Step 1 of checkout: how and when the guest wants the order. The guest picks the
// order type (only the types this outlet takes), the zone and delivery place (for a
// delivery), the room or table (for room service or dine-in), and the time. "Continue"
// checks the choices, asks for payment when money is due first, then opens review.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/format/ugx.dart';
import '../../../../../shared/payments/application/payments_providers.dart';
import '../../../../../shared/payments/domain/pay_method.dart';
import '../../../../../shared/session/sign_in_first.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/button/igongo_button.dart';
import '../../../../../shared/ui/field/igongo_field.dart';
import '../../../../../shared/ui/toast/igongo_toast.dart';
import '../../../application/checkout_draft_provider.dart';
import '../../../application/checkout_form_provider.dart';
import '../../../application/orders_providers.dart';
import '../../../domain/delivery_choice.dart';
import '../../../domain/order_type.dart';
import '../../../domain/payment_choice.dart';
import '../checkout_app_bar.dart';
import '../checkout_section_card.dart';
import '../delivery_location/delivery_location_screen.dart';
import '../payment/payment_step_screen.dart';
import '../review/review_order_screen.dart';

/// The order type and time step, the first page of checkout.
class OrderTypeScreen extends ConsumerStatefulWidget {
  /// Creates the step.
  const OrderTypeScreen({super.key});

  @override
  ConsumerState<OrderTypeScreen> createState() => _OrderTypeScreenState();
}

class _OrderTypeScreenState extends ConsumerState<OrderTypeScreen> {
  /// The room or table the guest typed (room service and dine-in).
  final _place = TextEditingController();

  /// The optional room number for a delivery.
  final _room = TextEditingController();

  /// True while the step waits for the payment choice or opens the next step.
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Step 1: a fresh checkout starts empty, so the typed fields start empty too.
    _place.text = ref.read(checkoutFormProvider).place;
    _room.text = ref.read(checkoutFormProvider).room;
  }

  @override
  void dispose() {
    _place.dispose();
    _room.dispose();
    super.dispose();
  }

  /// Saves the typed room or table into the form, then redraws.
  void _setPlace(String v) => ref.read(checkoutFormProvider.notifier).edit((f) => f.copyWith(place: v));

  /// Saves the typed delivery room number into the form.
  void _setRoom(String v) => ref.read(checkoutFormProvider.notifier).edit((f) => f.copyWith(room: v));

  /// Chooses an order type. A new type keeps the time and typed place the guest already gave.
  void _chooseType(String type) => ref.read(checkoutFormProvider.notifier).edit((f) => f.copyWith(type: type));

  /// Asks for a time today or tomorrow, at least [notice] minutes from now.
  Future<void> _pickTime(int notice) async {
    // Step 1: the earliest time allowed, and the clock to start from.
    final earliest = DateTime.now().add(Duration(minutes: notice));
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(earliest));
    if (time == null) return;
    // Step 2: that time today, or tomorrow when today's has passed.
    var at = DateTime(earliest.year, earliest.month, earliest.day, time.hour, time.minute);
    if (at.isBefore(earliest)) at = at.add(const Duration(days: 1));
    ref.read(checkoutFormProvider.notifier).edit((f) => f.copyWith(arriveAt: at));
  }

  /// Opens the delivery place step; its choice fills the form when the guest continues.
  Future<void> _chooseDeliveryPlace() async {
    final choice = await Navigator.of(context).push<DeliveryChoice>(
      MaterialPageRoute<DeliveryChoice>(
        builder: (routeContext) => DeliveryLocationScreen(onDeliver: (c) => Navigator.of(routeContext).pop(c)),
      ),
    );
    if (choice == null || !mounted) return;
    ref.read(checkoutFormProvider.notifier).edit((f) => f.copyWith(delivery: choice));
  }

  /// True when the server's rules want money before or at ordering for [type] (before or deposit).
  bool _paysNow(String type) {
    final pay = ref.read(orderingRulesProvider).valueOrNull?.types[type]?.payment;
    return pay == 'before' || pay == 'deposit';
  }

  /// The display name of a payment method key, or null when the methods are not loaded.
  String? _methodName(String key) {
    final outlet = ref.read(checkoutDraftProvider)?.outlet ?? '';
    final methods = ref.read(payMethodsProvider((module: 'food-ordering', outlet: outlet))).valueOrNull;
    for (final m in methods ?? <PayMethod>[]) {
      if (m.method == key) return m.name;
    }
    return null;
  }

  /// Checks the choices, then goes on to payment (when due first) and review.
  Future<void> _continue() async {
    final form = ref.read(checkoutFormProvider);
    final type = form.type;
    // Step 1: check the choices this order type needs.
    if (type == null) return showIgongoToast(context, 'Choose how you want it.');
    if (type == 'pre_order' && form.arriveAt == null) return showIgongoToast(context, 'Choose when you are coming.');
    if (type == 'dine_in' && form.arriveAt == null) return showIgongoToast(context, 'Choose what time you are coming.');
    if (type == 'delivery' && form.delivery == null) return showIgongoToast(context, 'Choose the delivery place.');
    if (type == 'delivery' && form.delivery!.place.trim().isEmpty) return showIgongoToast(context, 'Choose the delivery place.');
    if ((type == 'room_service' || type == 'dine_in') && form.place.trim().isEmpty) {
      return showIgongoToast(context, type == 'dine_in' ? 'Type your table.' : 'Type your room.');
    }
    // Step 2: a visitor signs in first; their choices stay on screen.
    if (!signedInOrAsk(context, ref)) return;
    final paysNow = _paysNow(type);
    setState(() => _busy = true);
    try {
      // Step 3: when money is due first, the payment step asks which method to use.
      if (paysNow) {
        final choice = await Navigator.of(context).push<PaymentChoice>(
          MaterialPageRoute(
            builder: (routeContext) => PaymentStepScreen(onChoose: (c) => Navigator.of(routeContext).pop(c)),
          ),
        );
        if (choice == null || !mounted) return;
        ref
            .read(checkoutFormProvider.notifier)
            .edit((f) => f.copyWith(payment: choice, paymentLabel: _methodName(choice.method)));
      }
      if (!mounted) return;
      // Step 4: review the order, where the guest places it.
      await Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => ReviewOrderScreen(payLater: !paysNow)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final form = ref.watch(checkoutFormProvider);
    final draft = ref.watch(checkoutDraftProvider);
    final rules = ref.watch(orderingRulesProvider).valueOrNull;
    final outlet = draft?.outlet ?? '';
    final lines = draft?.lines ?? const [];
    // The order types this outlet takes come from the server's rules.
    final types = rules?.typesAt(outlet) ?? const <String>[];
    // The takeaway container fee is the super admin's rule (0 = free).
    final containerCharge = form.type == 'takeaway' ? (rules?.containerFee ?? 0) : 0;
    final total = (draft?.subtotal ?? 0) + containerCharge;
    return Scaffold(
      backgroundColor: palette.background,
      appBar: const CheckoutAppBar(title: 'Order Details'),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.sm, IgongoSpace.lg, IgongoSpace.lg),
          child: IgongoButton(
            label: _busy ? 'Opening…' : 'Continue',
            icon: Icons.arrow_forward,
            expand: true,
            onPressed: _busy || lines.isEmpty || types.isEmpty ? null : _continue,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.sm, IgongoSpace.lg, IgongoSpace.lg),
        children: [
          // Step 2: the dishes being ordered, and what they come to before delivery.
          CheckoutSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your order', style: context.text.titleLarge),
                const SizedBox(height: IgongoSpace.xs),
                for (final l in lines)
                  Text('${l.quantity} × ${l.name}  ·  ${ugx(l.lineTotal)}', style: context.text.bodyMedium),
                const SizedBox(height: IgongoSpace.xs),
                Text(
                  'About ${ugx(total)} before delivery${containerCharge > 0 ? ' (container included)' : ''}',
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: IgongoSpace.md),
          // Step 3: how the guest wants it, from the types this outlet takes.
          if (rules == null) const LinearProgressIndicator(),
          if (rules != null && types.isEmpty) const Text('This outlet takes no app orders right now.'),
          Wrap(
            spacing: IgongoSpace.sm,
            children: [
              for (final t in orderTypes.where(types.contains))
                ChoiceChip(
                  label: Text(orderTypeWords(t)),
                  selected: form.type == t,
                  onSelected: (_) => _chooseType(t),
                ),
            ],
          ),
          // Step 4: delivery needs a place, chosen on the delivery step.
          if (form.type == 'delivery') ...[
            const SizedBox(height: IgongoSpace.md),
            ActionChip(
              label: Text(form.delivery == null ? 'Choose delivery place' : form.delivery!.place),
              onPressed: _chooseDeliveryPlace,
            ),
            const SizedBox(height: IgongoSpace.sm),
            IgongoField(label: 'Room number (optional)', controller: _room, onChanged: _setRoom),
          ],
          // Step 5: a room (room service) or a table (dine-in) is typed here.
          if (form.type == 'room_service' || form.type == 'dine_in') ...[
            const SizedBox(height: IgongoSpace.md),
            IgongoField(
              label: form.type == 'dine_in' ? 'Table' : 'Room number',
              controller: _place,
              onChanged: _setPlace,
            ),
          ],
          // Step 6: the time, for the types that take one.
          if (form.type == 'pre_order' || form.type == 'delivery' || form.type == 'takeaway' || form.type == 'dine_in') ...[
            const SizedBox(height: IgongoSpace.sm),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: Text(
                form.arriveAt == null
                    ? (form.type == 'pre_order' || form.type == 'dine_in'
                          ? 'What time are you coming?'
                          : 'As soon as possible (tap to set a time)')
                    : TimeOfDay.fromDateTime(form.arriveAt!).format(context),
              ),
              onTap: () => _pickTime(form.type == 'dine_in' ? 15 : (rules?.preorderMinNoticeMinutes ?? 60)),
            ),
          ],
          // Takeaway: containers are free unless the super admin set a price, which is shown here.
          if (containerCharge > 0) Text('Container +${ugx(containerCharge)}'),
          const SizedBox(height: IgongoSpace.xl),
        ],
      ),
    );
  }
}
