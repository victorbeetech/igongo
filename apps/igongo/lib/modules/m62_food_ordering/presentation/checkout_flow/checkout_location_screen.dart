// Step 1 of checkout: how the guest wants the food (only the types the super
// admin switched on for this outlet), where (zone and place, or a map point),
// and when (a time for pre-orders, dine-in, takeaway and timed deliveries).
// Continue goes to the payment step when the server's rule asks for money
// before the order, or straight to the review otherwise.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';

import '../../../../shared/theme/theme.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/field/igongo_field.dart';
import '../../../../shared/ui/toast/igongo_toast.dart';
import '../../application/cart_controller.dart';
import '../../application/orders_providers.dart';
import '../../application/saved_pin_providers.dart';
import '../../application/checkout_draft_controller.dart';
import '../../domain/checkout_draft.dart';
import '../../domain/delivery_pin.dart';
import '../../domain/delivery_zone.dart';
import '../../domain/order_type.dart';
import '../../domain/type_rule.dart';
import '../../../../shared/format/ugx.dart';
import '../map/delivery_pin_map.dart';
import 'checkout_app_bar.dart';
import 'checkout_payment_screen.dart';
import 'checkout_review_screen.dart';
import 'checkout_section_card.dart';
import 'checkout_step_bar.dart';

/// The location step (step 1 of 3).
class CheckoutLocationScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const CheckoutLocationScreen({super.key});

  @override
  ConsumerState<CheckoutLocationScreen> createState() => _CheckoutLocationScreenState();
}

class _CheckoutLocationScreenState extends ConsumerState<CheckoutLocationScreen> {
  /// The room, table or place text, kept in step with the draft.
  final _place = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Step 1: show the place the draft already has (a reorder or last time's place).
    _place.text = ref.read(checkoutDraftProvider).place;
  }

  @override
  void dispose() {
    _place.dispose();
    super.dispose();
  }

  /// Asks for a time today or tomorrow, at least [notice] minutes from now.
  Future<void> _pickTime(int notice) async {
    final earliest = DateTime.now().add(Duration(minutes: notice));
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(earliest));
    if (time == null) return;
    var at = DateTime(earliest.year, earliest.month, earliest.day, time.hour, time.minute);
    // A time already past today means tomorrow.
    if (at.isBefore(earliest)) at = at.add(const Duration(days: 1));
    ref.read(checkoutDraftProvider.notifier).setArriveAt(at);
  }

  /// The guest tapped the map: the point is taken with the zone and place typed, then saved for next time.
  Future<void> _onPinned(double lat, double lng) async {
    final draft = ref.read(checkoutDraftProvider);
    final place = draft.place.trim();
    final zone = draft.zone;
    // Step 1: a map point needs a zone and a place, since the rider reads the place.
    if (place.isEmpty || zone == null) return showIgongoToast(context, 'Choose the zone and type where to deliver first.');
    // Step 2: use the point and save it; a failed save still leaves the point in use.
    final saved = await ref
        .read(checkoutDraftProvider.notifier)
        .pin(DeliveryPin(label: place, zone: zone, lat: lat, lng: lng));
    if (!saved && mounted) showIgongoToast(context, 'Could not save your place. This order still uses it.');
  }

  /// Opens the payment step when the rule asks for money first, else the review. Shows what is missing first.
  void _continue(TypeRule? rule) {
    final problem = locationProblemOf(ref.read(checkoutDraftProvider));
    if (problem != null) return showIgongoToast(context, problem);
    // Step 3: money first (before or a deposit) goes to the payment step; later goes straight to the review.
    final payFirst = rule != null && (rule.payment == 'before' || rule.payment == 'deposit');
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => payFirst ? const CheckoutPaymentScreen() : const CheckoutReviewScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final draft = ref.watch(checkoutDraftProvider);
    final cart = ref.watch(cartProvider);
    final outlet = cart.outlet ?? '';
    final rulesAsync = ref.watch(orderingRulesProvider);
    final rules = rulesAsync.valueOrNull;
    final zones = ref.watch(zonesProvider).valueOrNull ?? const <DeliveryZone>[];
    // The order types this outlet takes come from the server's rules.
    final types = rules?.typesAt(outlet) ?? const <String>[];
    final type = draft.type;
    final rule = type == null ? null : rules?.types[type];
    return Scaffold(
      backgroundColor: palette.background,
      appBar: const CheckoutAppBar(title: 'Location'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.sm, IgongoSpace.lg, IgongoSpace.xxl),
        children: [
          // Step 1: progress through the checkout.
          const CheckoutStepBar(step: 1, stepName: 'Location'),
          const SizedBox(height: IgongoSpace.lg),
          // Step 2: the order types, or a loading, empty or error state.
          if (rulesAsync.isLoading) const LinearProgressIndicator(),
          if (rulesAsync.hasError) const Text('Could not load how this outlet takes orders. Try again.'),
          if (rules != null && types.isEmpty) const Text('This outlet takes no app orders right now.'),
          Wrap(
            spacing: IgongoSpace.sm,
            runSpacing: IgongoSpace.sm,
            children: [
              for (final t in orderTypes.where(types.contains))
                ChoiceChip(
                  label: Text(orderTypeWords(t)),
                  selected: type == t,
                  onSelected: (_) {
                    final last = ref.read(lastDeliveryProvider);
                    ref
                        .read(checkoutDraftProvider.notifier)
                        .setType(t, lastZone: last.zone, lastPlace: last.place);
                    // Keep the text box in step with the place the draft now has.
                    _place.text = ref.read(checkoutDraftProvider).place;
                  },
                ),
            ],
          ),
          const SizedBox(height: IgongoSpace.lg),
          // Step 3: delivery's zone, saved place and map.
          if (type == 'delivery') ...[
            Wrap(
              spacing: IgongoSpace.sm,
              runSpacing: IgongoSpace.sm,
              children: [
                for (final z in zones)
                  ChoiceChip(
                    label: Text('${z.name} +${ugx(z.fee)}'),
                    selected: draft.zone == z.zone,
                    onSelected: (_) => ref.read(checkoutDraftProvider.notifier).setZone(z.zone),
                  ),
              ],
            ),
            if (ref.watch(savedPinProvider).valueOrNull case final saved?)
              ActionChip(
                label: Text('Use my saved place: ${saved.label}'),
                onPressed: () {
                  ref.read(checkoutDraftProvider.notifier).useSavedPin(saved);
                  _place.text = saved.label;
                },
              ),
            DeliveryPinMap(pin: draft.confirmedPin, onPinned: _onPinned),
          ],
          // Step 4: the place text, for delivery, room service and dine-in.
          if (type == 'delivery' || type == 'room_service' || type == 'dine_in') ...[
            const SizedBox(height: IgongoSpace.md),
            IgongoField(
              label: switch (type) {
                'delivery' => 'Where to deliver',
                'dine_in' => 'Table',
                _ => 'Room number',
              },
              controller: _place,
              onChanged: (v) => ref.read(checkoutDraftProvider.notifier).setPlace(v),
            ),
          ],
          // Step 5: the time, for pre-orders, dine-in, takeaway and timed deliveries.
          if (type == 'pre_order' || type == 'delivery' || type == 'takeaway' || type == 'dine_in')
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: Text(
                draft.arriveAt == null
                    ? (type == 'pre_order' || type == 'dine_in'
                          ? 'What time are you coming?'
                          : 'As soon as possible (tap to set a time)')
                    : TimeOfDay.fromDateTime(draft.arriveAt!).format(context),
              ),
              onTap: () => _pickTime(type == 'dine_in' ? 15 : (rules?.preorderMinNoticeMinutes ?? 60)),
            ),
          // Step 6: delivery is confirmed before going on.
          if (type == 'delivery')
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                draft.zone == null || draft.place.trim().isEmpty
                    ? 'Choose a zone and type where to deliver'
                    : 'Confirm delivery to ${draft.place.trim()}',
              ),
              value: draft.isConfirmed,
              onChanged: draft.zone == null || draft.place.trim().isEmpty
                  ? null
                  : (v) => ref.read(checkoutDraftProvider.notifier).setConfirmed(v ?? false),
            ),
          // Step 7: a short summary of the type's rule, so the guest knows when they pay.
          if (rule != null)
            CheckoutSectionCard(
              child: Text(
                rule.payment == 'later'
                    ? 'You pay after the order, at the desk or to the waiter.'
                    : 'You pay for this order at the next step.',
                style: context.text.bodyMedium?.copyWith(color: palette.textMuted),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(IgongoSpace.lg, 0, IgongoSpace.lg, IgongoSpace.md),
        child: IgongoButton(
          label: 'Continue',
          icon: Icons.arrow_forward,
          expand: true,
          onPressed: type == null ? null : () => _continue(rule),
        ),
      ),
    );
  }
}
