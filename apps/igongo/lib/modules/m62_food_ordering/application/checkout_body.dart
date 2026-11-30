// Builds the order body the API takes, from the dishes in the draft and the
// guest's choices in the form. The same body prices the order (quote) and places it.

import '../../../shared/api/api_client.dart';
import '../domain/checkout_form.dart';
import 'checkout_draft_provider.dart';

/// The order body for [draft] with the choices in [form]: type, time, place, notes, allergies and promo code.
Json checkoutBody(CheckoutDraft draft, CheckoutForm form) {
  // Step 1: the type and the dishes the guest is ordering.
  final type = form.type ?? '';
  final place = form.place.trim();
  final room = form.room.trim();
  final delivery = form.delivery;
  return {
    'outlet': draft.outlet,
    'type': type,
    'lines': [for (final l in draft.lines) l.toJson()],
    // Step 2: when the guest is coming, when they chose a time.
    if (form.arriveAt != null) 'arriveAt': form.arriveAt!.toUtc().toIso8601String(),
    // Step 3: where it goes. A delivery sends its place, zone and map point, and the room when typed.
    if (type == 'delivery')
      'deliverTo': {
        'label': delivery?.place ?? '',
        'zone': delivery?.zone,
        'lat': delivery?.pin?.lat,
        'lng': delivery?.pin?.lng,
        if (room.isNotEmpty) 'room': room,
      },
    if (type == 'room_service') 'deliverTo': {'label': 'Room $place', 'zone': null, 'lat': null, 'lng': null},
    if (type == 'dine_in') 'table': place,
    // Step 4: the guest's words for the kitchen, the allergies and the promo code, when typed.
    if (form.notes.trim().isNotEmpty) 'notes': form.notes.trim(),
    if (form.allergies.trim().isNotEmpty) 'allergies': form.allergies.trim(),
    if (form.promoCode.trim().isNotEmpty) 'promoCode': form.promoCode.trim(),
  };
}
