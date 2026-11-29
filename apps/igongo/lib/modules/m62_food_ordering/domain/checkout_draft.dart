// The guest's choices in one checkout, from the first step to "Place your
// order": how they want it, where, when, the notes, allergies, the code, the
// pay method and the one checkout key that stops a double tap ordering twice.
// It is a plain value; the controller replaces it on every change.

import '../../../shared/api/api_client.dart';
import 'cart_line.dart';
import 'cart_quote.dart';
import 'delivery_pin.dart';

/// One checkout's choices.
class CheckoutDraft {
  /// Creates a draft; every field starts empty.
  const CheckoutDraft({
    required this.requestKey,
    this.type,
    this.zone,
    this.place = '',
    this.arriveAt,
    this.pin,
    this.confirmedFor,
    this.notes = '',
    this.allergies = '',
    this.promo = '',
    this.quote,
    this.method,
    this.phone = '',
  });

  /// This checkout's key: the same order comes back if "Place your order" is tapped twice.
  final String requestKey;

  /// The order type (`delivery`, `room_service`, `dine_in`, `takeaway`, `pre_order`), or null.
  final String? type;

  /// The delivery zone's key, or null.
  final String? zone;

  /// The room, table, or where to deliver (the address the rider reads).
  final String place;

  /// When the guest is coming or wants it, or null for as soon as possible.
  final DateTime? arriveAt;

  /// The map point chosen for the delivery, or null.
  final DeliveryPin? pin;

  /// The zone and place the guest confirmed for delivery ("zone|place"); null until confirmed.
  final String? confirmedFor;

  /// A note for the kitchen.
  final String notes;

  /// Allergies the kitchen must know about.
  final String allergies;

  /// A promo or voucher code typed by the guest (the server decides if it works).
  final String promo;

  /// The server's last price for this draft, or null until priced.
  final CartQuote? quote;

  /// The pay method key the guest chose (such as `mtn_momo`), or null.
  final String? method;

  /// The phone number that pays, for mobile money.
  final String phone;

  /// True when the zone and place still match what the guest confirmed.
  bool get isConfirmed => confirmedFor != null && confirmedFor == '$zone|${place.trim()}';

  /// The map point, only while the zone and place still match the pin it was chosen for (else null).
  DeliveryPin? get confirmedPin {
    final p = pin;
    if (p == null || p.label != place.trim() || p.zone != zone) return null;
    return p;
  }

  /// The cart and details as the API takes them, for [outlet] and [lines].
  Json toBody(String outlet, List<CartLine> lines) {
    final type = this.type ?? '';
    final where = place.trim();
    final notes = this.notes.trim();
    final allergies = this.allergies.trim();
    final promo = this.promo.trim();
    return {
      'outlet': outlet,
      'type': type,
      'lines': [for (final l in lines) l.toJson()],
      // Dine-in, takeaway, delivery and pre-order all send the guest's time to the API.
      'arriveAt': ?arriveAt?.toUtc().toIso8601String(),
      // Delivery sends the map point too, when the guest chose one on the map for this place.
      if (type == 'delivery')
        'deliverTo': {'label': where, 'zone': zone, 'lat': confirmedPin?.lat, 'lng': confirmedPin?.lng},
      if (type == 'room_service') 'deliverTo': {'label': 'Room $where', 'zone': null, 'lat': null, 'lng': null},
      if (type == 'dine_in') 'table': where,
      if (notes.isNotEmpty) 'notes': notes,
      if (allergies.isNotEmpty) 'allergies': allergies,
      if (promo.isNotEmpty) 'promoCode': promo,
    };
  }

  /// A copy with the given fields changed. A null argument keeps the old value.
  CheckoutDraft copyWith({
    String? type,
    String? zone,
    String? place,
    DateTime? arriveAt,
    DeliveryPin? pin,
    String? confirmedFor,
    String? notes,
    String? allergies,
    String? promo,
    CartQuote? quote,
    String? method,
    String? phone,
  }) => CheckoutDraft(
    requestKey: requestKey,
    type: type ?? this.type,
    zone: zone ?? this.zone,
    place: place ?? this.place,
    arriveAt: arriveAt ?? this.arriveAt,
    pin: pin ?? this.pin,
    confirmedFor: confirmedFor ?? this.confirmedFor,
    notes: notes ?? this.notes,
    allergies: allergies ?? this.allergies,
    promo: promo ?? this.promo,
    quote: quote ?? this.quote,
    method: method ?? this.method,
    phone: phone ?? this.phone,
  );
}

/// Checks the location step for [type]: returns what is missing, or null when it is complete.
/// Delivery needs a zone, a place and the confirmation; room service and dine-in need a room or table;
/// pre-order and dine-in need a time.
String? locationProblemOf(CheckoutDraft d) {
  final type = d.type;
  final hasPlace = d.place.trim().isNotEmpty;
  if (type == null) return 'Choose how you want it.';
  if (type == 'pre_order' && d.arriveAt == null) return 'Choose when you are coming.';
  if (type == 'dine_in' && d.arriveAt == null) return 'Choose what time you are coming.';
  if (type == 'delivery' && (d.zone == null || !hasPlace)) return 'Choose the zone and type where to deliver.';
  if (type == 'room_service' && !hasPlace) return 'Type your room.';
  if (type == 'dine_in' && !hasPlace) return 'Type your table.';
  if (type == 'delivery' && !d.isConfirmed) return 'Confirm the delivery location.';
  return null;
}
