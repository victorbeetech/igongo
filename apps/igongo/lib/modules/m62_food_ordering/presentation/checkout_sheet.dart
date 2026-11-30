// Checkout for the dish (or dishes) the guest chose to order now: how the guest
// wants it (only the types the super admin switched on for this outlet), when
// (pre-orders and timed deliveries: "1 kg fried beef, I'm coming at 4 PM"),
// where (delivery zone and place, room or table), notes, allergies and a promo
// or voucher code ("Apply" asks the server for the price; the app never works
// out a discount). Placing it sends one checkout key, so a double tap never
// orders twice, then opens the pay sheet when the rules ask for money first.
// There is no cart: the lines come in from the dish page.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/api/api_client.dart';
import '../../../shared/api/api_exception.dart';
import '../../../shared/format/request_key.dart';
import '../../../shared/format/ugx.dart';
import '../../../shared/payments/presentation/pay_sheet.dart';
import '../../../shared/session/sign_in_first.dart';
import '../../../shared/theme/theme.dart';
import '../../../shared/ui/button/igongo_button.dart';
import '../../../shared/ui/field/igongo_field.dart';
import '../../../shared/ui/toast/igongo_toast.dart';
import '../application/last_delivery_provider.dart';
import '../application/orders_providers.dart';
import '../application/saved_pin_providers.dart';
import '../application/checkout_draft_provider.dart';
import '../domain/payment_choice.dart';
import 'checkout_flow/payment/payment_step_screen.dart';
import 'checkout_flow/review/review_order_screen.dart';
import 'checkout_flow/order_tracking/live_tracker_screen.dart';
import '../../../shared/payments/application/payments_providers.dart';
import '../../../shared/payments/domain/pay_method.dart';
import '../../m57_loyalty/points/application/points_providers.dart';
import '../../m57_loyalty/points/presentation/points_use_switch.dart';
import '../domain/delivery_choice.dart';
import '../domain/delivery_pin.dart';
import '../domain/dish_line.dart';
import '../domain/order_quote.dart';
import '../domain/order_type.dart';
import 'checkout_flow/checkout_app_bar.dart';
import 'checkout_flow/delivery_location/delivery_location_screen.dart';
import 'map/delivery_pin_map.dart';

/// Opens the checkout for [lines] at [outlet] as a full page with the design's header.
/// Resolves to true when the order was placed.
Future<bool?> openCheckoutSheet(BuildContext context, {required String outlet, required List<DishLine> lines}) {
  // Step 1: store the order as the shared checkout draft, so the checkout screens read the same live order.
  ProviderScope.containerOf(context)
      .read(checkoutDraftProvider.notifier)
      .set(CheckoutDraft(outlet: outlet, lines: lines));
  // Step 2: open the order as a full page (not a bottom sheet), so it uses the same header as the design steps.
  return Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      builder: (_) => Scaffold(
        backgroundColor: context.palette.background,
        appBar: const CheckoutAppBar(title: 'Order Details'),
        body: SafeArea(child: CheckoutSheet(outlet: outlet, lines: lines)),
      ),
    ),
  );
}

/// The checkout sheet for the dishes being ordered now at [outlet].
class CheckoutSheet extends ConsumerStatefulWidget {
  /// Creates the sheet for [lines] from [outlet].
  const CheckoutSheet({super.key, required this.outlet, required this.lines});

  /// The venue the order is for.
  final String outlet;

  /// The dishes being ordered (from the dish page, or a past order to order again).
  final List<DishLine> lines;

  @override
  ConsumerState<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<CheckoutSheet> {
  final _place = TextEditingController();
  // The guest's room number for a delivery (optional).
  final _room = TextEditingController();
  final _notes = TextEditingController();
  final _allergies = TextEditingController();
  final _promo = TextEditingController();

  /// This checkout's key: the same order comes back if "Place order" is tapped twice.
  final _requestKey = newRequestKey();

  /// The server's price for the chosen order type, once "Apply" has asked for it.
  OrderQuote? _quote;

  /// Whether the guest wants to spend points on this order (only offered while the programme is on).
  bool _usePoints = false;

  /// The order type the guest chose, or null until one is chosen.
  String? _type;

  /// The delivery zone the guest chose, or null.
  String? _zone;

  /// When the guest is coming (pre-order, dine-in, takeaway or delivery), or null for as soon as possible.
  DateTime? _arriveAt;

  /// True while the order is being placed (the button shows "Placing…").
  bool _busy = false;

  /// The zone and place the guest confirmed for delivery ("zone|place"); null until confirmed.
  String? _confirmedFor;

  /// The map point chosen for the delivery, or null.
  DeliveryPin? _pin;

  @override
  void dispose() {
    _place.dispose();
    _room.dispose();
    _notes.dispose();
    _allergies.dispose();
    _promo.dispose();
    super.dispose();
  }

  /// Asks for a time today or tomorrow, at least [notice] minutes from now.
  Future<void> _pickTime(int notice) async {
    // Step 1: the earliest time allowed, and the clock to start from.
    final earliest = DateTime.now().add(Duration(minutes: notice));
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(earliest));
    if (time == null) return;
    // Step 2: that time today, or tomorrow when today's has passed.
    var at = DateTime(earliest.year, earliest.month, earliest.day, time.hour, time.minute);
    if (at.isBefore(earliest)) at = at.add(const Duration(days: 1));
    setState(() => _arriveAt = at);
  }

  /// Opens the delivery step; when the guest continues, its zone, place and map point fill this sheet.
  Future<void> _chooseDeliveryPlace() async {
    final choice = await Navigator.of(context).push<DeliveryChoice>(
      MaterialPageRoute<DeliveryChoice>(
        builder: (routeContext) => DeliveryLocationScreen(
          // Step 2: the step returns the choice to the sheet by closing itself with it.
          onDeliver: (c) => Navigator.of(routeContext).pop(c),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    setState(() {
      _zone = choice.zone;
      _place.text = choice.place;
      _pin = choice.pin;
    });
  }

  /// Text of [c], or null when empty.
  static String? _text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  /// True when the guest confirmed the zone and place now showing.
  bool get _isConfirmed => _confirmedFor != null && _confirmedFor == '$_zone|${_text(_place)}';

  /// The map point, only while the zone and place still match the pin it was chosen for (else null).
  DeliveryPin? get _confirmedPin {
    final pin = _pin;
    if (pin == null || pin.label != _text(_place) || pin.zone != _zone) return null;
    return pin;
  }

  /// Fills the zone and place from the guest's saved pin, and keeps its map point.
  void _useSavedPin(DeliveryPin pin) {
    setState(() {
      _zone = pin.zone;
      _place.text = pin.label;
      _pin = pin;
    });
  }

  /// The guest tapped the map: the point is taken with the zone and place typed, then saved for next time.
  Future<void> _onPinned(double lat, double lng) async {
    // Step 1: a map point needs a zone and a place, since the rider reads the place.
    final place = _text(_place);
    final zone = _zone;
    if (place == null || zone == null) {
      return showIgongoToast(context, 'Choose the zone and type where to deliver first.');
    }
    final pin = DeliveryPin(label: place, zone: zone, lat: lat, lng: lng);
    // Step 2: use the point for this order straight away.
    setState(() => _pin = pin);
    // Step 3: save the point on the server so it is remembered for the guest's next order.
    try {
      await ref.read(savedPinApiProvider).save(pin);
      ref.invalidate(savedPinProvider);
    } on ApiException {
      // Step 4: the order still uses the point; only the "saved" copy failed.
      if (mounted) showIgongoToast(context, 'Could not save your place. This order still uses it.');
    }
  }

  /// The dishes and details as the API takes them.
  Json _body(String type) {
    final place = _text(_place);
    final notes = _text(_notes);
    return {
      'outlet': widget.outlet,
      'type': type,
      'lines': [for (final l in widget.lines) l.toJson()],
      // Dine-in, takeaway, delivery and pre-order all send the guest's time to the API.
      'arriveAt': ?_arriveAt?.toUtc().toIso8601String(),
      // Delivery sends the map point too, when the guest chose one on the map for this place.
      // The room number is sent only when the guest typed one.
      if (type == 'delivery')
        'deliverTo': {
          'label': place ?? '',
          'zone': _zone,
          'lat': _confirmedPin?.lat,
          'lng': _confirmedPin?.lng,
          'room': ?_text(_room),
        },
      if (type == 'room_service') 'deliverTo': {'label': 'Room $place', 'zone': null, 'lat': null, 'lng': null},
      if (type == 'dine_in') 'table': place,
      'notes': ?notes,
      'allergies': ?_text(_allergies),
      'promoCode': ?_text(_promo),
    };
  }

  /// Asks the server for the price with the code (and the delivery fee).
  Future<void> _applyCode() async {
    final type = _type;
    if (type == null) return showIgongoToast(context, 'Choose how you want it first.');
    if (type == 'delivery' && _zone == null) return showIgongoToast(context, 'Choose the zone first.');
    try {
      final quote = await ref.read(ordersApiProvider).quote(_body(type));
      if (mounted) setState(() => _quote = quote);
    } on Exception catch (e) {
      if (mounted) {
        setState(() => _quote = null);
        showIgongoToast(context, '$e');
      }
    }
  }

  /// Opens the payment step and returns the guest's choice, or null when they back out.
  Future<PaymentChoice?> _choosePayment() {
    return Navigator.of(context).push<PaymentChoice>(
      MaterialPageRoute(
        builder: (routeContext) => PaymentStepScreen(onChoose: (c) => Navigator.of(routeContext).pop(c)),
      ),
    );
  }

  /// The payment method the guest chose on the payment step, passed on to the pay sheet.
  String? _payMethod;

  /// True when the server's rules want money before or at ordering for [type].
  bool _paysNow(String type) {
    final pay = ref.read(orderingRulesProvider).valueOrNull?.types[type]?.payment;
    return pay == 'before' || pay == 'deposit';
  }

  /// Where the order goes, for the review's destination card: the delivery place, or the room,
  /// table, pickup or arrival words for the other types. Only a delivery has a zone and a map point.
  DeliveryChoice _destination(String? type) {
    final where = _text(_place) ?? '';
    final words = switch (type) {
      'delivery' => where,
      'room_service' => 'Room $where',
      'dine_in' => 'Table $where',
      'takeaway' => 'Takeaway pickup',
      _ => _arriveAt == null ? 'As soon as possible' : TimeOfDay.fromDateTime(_arriveAt!).format(context),
    };
    return DeliveryChoice(zone: type == 'delivery' ? _zone : null, place: words, pin: type == 'delivery' ? _confirmedPin : null);
  }

  /// Opens the review step with the delivery place, the payment and the order; true when the guest places it.
  Future<bool?> _reviewOrder(PaymentChoice? choice, String? payLabel, {required bool payLater}) {
    final draft = ref.read(checkoutDraftProvider);
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (routeContext) => ReviewOrderScreen(
          draft: draft,
          delivery: _destination(_type),
          payment: choice,
          paymentLabel: payLabel,
          payLater: payLater,
          quote: _quote,
          deliveryMinutes: ref.read(zonesProvider).valueOrNull?.where((z) => z.zone == _zone).firstOrNull?.minutes ?? 0,
          onPlace: () => Navigator.of(routeContext).pop(true),
        ),
      ),
    );
  }

  /// The display name of a payment method key, or null when the methods are not loaded.
  String? _methodName(String key) {
    final methods = ref.read(payMethodsProvider((module: 'food-ordering', outlet: widget.outlet))).valueOrNull;
    for (final m in methods ?? <PayMethod>[]) {
      if (m.method == key) return m.name;
    }
    return null;
  }

  /// Places the order, then pays when money is due now.
  Future<void> _placeOrder() async {
    final type = _type;
    // Step 1: check the form has what this order type needs.
    if (type == null) return showIgongoToast(context, 'Choose how you want it.');
    if (type == 'pre_order' && _arriveAt == null) return showIgongoToast(context, 'Choose when you are coming.');
    if (type == 'dine_in' && _arriveAt == null) return showIgongoToast(context, 'Choose what time you are coming.');
    if (type == 'delivery' && (_zone == null || _text(_place) == null)) {
      return showIgongoToast(context, 'Choose the zone and type where to deliver.');
    }
    if ((type == 'room_service' || type == 'dine_in') && _text(_place) == null) {
      return showIgongoToast(context, type == 'dine_in' ? 'Type your table.' : 'Type your room.');
    }
    if (type == 'delivery' && !_isConfirmed) return showIgongoToast(context, 'Confirm the delivery location.');
    // A visitor signs in first; their choices stay on screen.
    if (!signedInOrAsk(context, ref)) return;
    // Step 3a: every order type chooses how to pay (when the rules ask for money first), then reviews the order.
    // The rules say when money is due: "before" or "deposit" opens the payment step; "later" does not.
    final paysNow = _paysNow(type);
    PaymentChoice? choice;
    String? payLabel;
    if (paysNow) {
      choice = await _choosePayment();
      if (choice == null || !mounted) return;
      payLabel = _methodName(choice.method);
      _payMethod = choice.method;
    }
    final reviewed = await _reviewOrder(choice, payLabel, payLater: !paysNow);
    if (reviewed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      // Step 2: place it; the API prices it again and applies the rules and the code.
      // Points: only when the guest switched them on, and never more than the quoted total allows.
      final wallet = ref.read(pointsWalletProvider).valueOrNull;
      final quote = _quote;
      final points = _usePoints && wallet != null && quote != null ? wallet.pointsFor(quote.total) : 0;
      final order = await ref.read(ordersApiProvider).place({
        ..._body(type),
        'requestKey': _requestKey,
        if (points > 0) 'pointsToSpend': points,
      });
      if (type == 'delivery') ref.read(lastDeliveryProvider.notifier).set(_zone, _text(_place) ?? '');
      ref.invalidate(myOrdersProvider);
      if (!mounted) return;
      // Step 3: close the sheet (the dish page then closes too) and pay now when the order waits for payment.
      // Keep the navigator: the sheet closes, and the tracker opens from the same navigator.
      final navigator = Navigator.of(context);
      navigator.pop(true);
      if (order.status == 'awaiting_payment' && order.owed > 0) {
        await showPaySheet(
          context,
          module: 'food-ordering',
          recordId: order.id,
          label: 'Order ${order.number}',
          owed: order.owed,
          outlet: widget.outlet,
          // The method chosen on the payment step is already selected in the pay sheet.
          preselect: _payMethod,
        );
        ref.invalidate(myOrdersProvider);
      }
      // Step 3c: every order type opens its live tracker straight away.
      // Open it once the sheet has left the screen, so the new route is not removed with it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigator.push(MaterialPageRoute<void>(builder: (_) => LiveTrackerScreen(orderId: order.id)));
      });
    } on Exception catch (e) {
      if (mounted) showIgongoToast(context, '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rules = ref.watch(orderingRulesProvider).valueOrNull;
    final zones = ref.watch(zonesProvider).valueOrNull ?? const [];
    // The order types this outlet takes come from the server's rules.
    final types = rules?.typesAt(widget.outlet) ?? const <String>[];
    // The takeaway container fee is the super admin's rule (0 = free); the server adds it to the total.
    final containerCharge = _type == 'takeaway' ? (rules?.containerFee ?? 0) : 0;
    final total = widget.lines.fold(0, (sum, l) => sum + l.lineTotal) + containerCharge;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        IgongoSpace.lg,
        IgongoSpace.lg,
        IgongoSpace.lg,
        IgongoSpace.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: IgongoSpace.md,
          children: [
            Text('Your order', style: context.text.titleLarge),
            for (final l in widget.lines)
              Row(
                children: [
                  Expanded(child: Text('${l.quantity} × ${l.name}')),
                  Text(ugx(l.lineTotal)),
                ],
              ),
            Text(
              'About ${ugx(total)} before delivery${containerCharge > 0 ? ' (container included)' : ''}',
              style: context.text.bodySmall,
            ),
            if (rules == null) const LinearProgressIndicator(),
            if (rules != null && types.isEmpty) const Text('This outlet takes no app orders right now.'),
            Wrap(
              spacing: IgongoSpace.sm,
              children: [
                for (final t in orderTypes.where(types.contains))
                  ChoiceChip(
                    label: Text(orderTypeWords(t)),
                    selected: _type == t,
                    onSelected: (_) => setState(() {
                      _type = t;
                      // Delivery: fill in last time's location (the guest must still confirm it).
                      final last = ref.read(lastDeliveryProvider);
                      if (t == 'delivery' && _zone == null && _place.text.isEmpty) {
                        _zone = last.zone;
                        _place.text = last.place;
                      }
                    }),
                  ),
              ],
            ),
            if (_type == 'delivery')
              Wrap(
                spacing: IgongoSpace.sm,
                children: [
                  for (final z in zones)
                    ChoiceChip(
                      label: Text('${z.name} +${ugx(z.fee)}'),
                      selected: _zone == z.zone,
                      onSelected: (_) => setState(() => _zone = z.zone),
                    ),
                ],
              ),
            // Delivery: the guest's saved pin can be reused, and the map (when set up) picks a point.
            if (_type == 'delivery') ...[
              // Step 1: open the delivery step, which fills the zone and place here when the guest continues.
              ActionChip(label: const Text('Choose delivery place'), onPressed: _chooseDeliveryPlace),
              if (ref.watch(savedPinProvider).valueOrNull case final saved?)
                ActionChip(label: Text('Use my saved place: ${saved.label}'), onPressed: () => _useSavedPin(saved)),
              DeliveryPinMap(pin: _confirmedPin, onPinned: _onPinned),
            ],
            if (_type == 'delivery' || _type == 'room_service' || _type == 'dine_in')
              IgongoField(
                label: switch (_type) {
                  'delivery' => 'Where to deliver',
                  'dine_in' => 'Table',
                  _ => 'Room number',
                },
                controller: _place,
                // Redraw as the guest types, so the delivery confirmation always shows the current place.
                onChanged: (_) => setState(() {}),
              ),
            // A delivery to a room: the room number helps the rider find the guest. Optional.
            if (_type == 'delivery') IgongoField(label: 'Room number (optional)', controller: _room),
            if (_type == 'pre_order' || _type == 'delivery' || _type == 'takeaway' || _type == 'dine_in')
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.schedule),
                title: Text(
                  _arriveAt == null
                      ? (_type == 'pre_order' || _type == 'dine_in'
                            ? 'What time are you coming?'
                            : 'As soon as possible (tap to set a time)')
                      : TimeOfDay.fromDateTime(_arriveAt!).format(context),
                ),
                onTap: () => _pickTime(_type == 'dine_in' ? 15 : (rules?.preorderMinNoticeMinutes ?? 60)),
              ),
            // Takeaway: containers are free unless the super admin set a price, which is shown here.
            if (containerCharge > 0) Text('Container +${ugx(containerCharge)}'),
            // Delivery: the guest confirms the location before ordering.
            if (_type == 'delivery')
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  _zone == null || _text(_place) == null
                      ? 'Choose a zone and type where to deliver'
                      : 'Confirm delivery to ${zones.where((z) => z.zone == _zone).firstOrNull?.name ?? ''}: ${_text(_place)}',
                ),
                value: _isConfirmed,
                onChanged: _zone == null || _text(_place) == null
                    ? null
                    : (v) => setState(() => _confirmedFor = (v ?? false) ? '$_zone|${_text(_place)}' : null),
              ),
            IgongoField(label: 'Notes for the kitchen', controller: _notes),
            IgongoField(label: 'Allergies', controller: _allergies),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: IgongoSpace.sm,
              children: [
                Expanded(
                  child: IgongoField(label: 'Promo or voucher code', controller: _promo),
                ),
                IgongoButton(label: 'Apply', variant: ButtonVariant.secondary, onPressed: _applyCode),
              ],
            ),
            // The points switch appears once the order is quoted, and only while the programme is on.
            if (_quote case final q?)
              PointsUseSwitch(total: q.total, on: _usePoints, onChanged: (v) => setState(() => _usePoints = v)),
            if (_quote case final q?)
              Text(
                [
                  if (q.discount > 0) '${q.promoLabel ?? 'Code'}: −${ugx(q.discount)}',
                  if (q.deliveryFee > 0) 'Delivery ${ugx(q.deliveryFee)}',
                  if (q.containerFee > 0) 'Container ${ugx(q.containerFee)}',
                  'Total ${ugx(q.total)}',
                ].join(' · '),
                style: context.text.titleMedium,
              ),
            IgongoButton(
              label: _busy ? 'Placing…' : 'Place order',
              expand: true,
              onPressed: _busy || widget.lines.isEmpty || types.isEmpty ? null : _placeOrder,
            ),
          ],
        ),
      ),
    );
  }
}
