// The delivery place the guest picked on the delivery step: the zone it goes
// to, the words the rider reads, and the map point when the guest saved one.
// One model, one file; the checkout sheet fills its fields from this.

import 'delivery_pin.dart';

/// The guest's delivery place choice from the delivery step.
class DeliveryChoice {
  /// Creates a choice for [zone] with the rider's [place] words, and the map [pin] when there is one.
  const DeliveryChoice({required this.zone, required this.place, this.pin});

  /// The delivery zone key, or null when none is chosen.
  final String? zone;

  /// The words the rider reads, such as "Chalet 14 - Mugore Wing".
  final String place;

  /// The saved map point for this place, or null when none is saved.
  final DeliveryPin? pin;
}
